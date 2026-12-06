#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Host-only regression tests: MAP RVAs, cbuffer ABI, exact detile address code."""
import importlib.util
from pathlib import Path
import os
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
os.chdir(ROOT)


def module(name, file):
    spec = importlib.util.spec_from_file_location(name, file)
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


class PortTools(unittest.TestCase):
    def test_uwp_automation_ordinals(self):
        checker = module('uwp_imports', ROOT / 'tools/ci/check_uwp_imports.py')
        self.assertEqual(checker.parse('    OLEAUT32.dll\n        Ordinal     6\n'),
                         {'oleaut32.dll': ['Ordinal#6']})
        with tempfile.TemporaryDirectory(prefix='gr2-import-') as tmp:
            path = Path(tmp) / 'imports.txt'
            fixtures = [
                ('        Ordinal     6\n', 0),
                ('        Ordinal 2\n        Ordinal 4\n        Ordinal 9\n', 0),
                ('        Ordinal 200\n        Ordinal 201\n        Ordinal 6\n        Ordinal 7\n', 0),
                ('        6 SysFreeString\n        7 SysStringLen\n', 0),
                ('        Ordinal 99999\n', 1),
                ('        Ordinal 33\n', 1),  # RegisterActiveObject is desktop.
                ('        21 RegisterActiveObject\n', 1),
                ('', 1), ('        unparsed import data\n', 1),
                ('        Ordinal 6\n        Ordinal 99999\n', 1),
            ]
            for body, expected in fixtures:
                path.write_text('    oleaut32.dll\n' + body)
                result = subprocess.run(['python3', str(ROOT / 'tools/ci/check_uwp_imports.py'),
                                         '--exe', 'test.exe', '--imports-file', str(path)],
                                        capture_output=True, text=True)
                self.assertEqual(result.returncode, expected, result.stdout)

    def test_uwp_dxgi_symbol_allowlist(self):
        with tempfile.TemporaryDirectory(prefix='gr2-import-') as tmp:
            path = Path(tmp) / 'imports.txt'
            for symbol, expected in [('CreateDXGIFactory2', 0), ('CreateDXGIFactory', 1),
                                     ('DXGIGetDebugInterface1', 1), ('', 1)]:
                path.write_text('    dxgi.dll\n' + (f'        12 {symbol}\n' if symbol else ''))
                result = subprocess.run(['python3', str(ROOT / 'tools/ci/check_uwp_imports.py'),
                                         '--exe', 'test.exe', '--imports-file', str(path)],
                                        capture_output=True, text=True)
                self.assertEqual(result.returncode, expected, result.stdout)

    def test_dxc_scalar_splat_regression(self):
        checker = module('hlsl_structure', ROOT / 'tools/shaders/check_hlsl_structure.py')
        with tempfile.TemporaryDirectory(prefix='gr2-hlsl-') as tmp:
            path = Path(tmp) / 'bad.frag.hlsl'
            path.write_text('float4 main() : SV_Target { return float4(0.0); }')
            self.assertTrue(any('scalar-splat' in p for p in checker.check_file(path)))
            path.write_text('float4 main() : SV_Target { return float4(0.0, 0.0, 0.0, 0.0); }')
            self.assertEqual(checker.check_file(path), [])

    def test_hlsl_transitive_root_blocks(self):
        checker = module('hlsl_structure', ROOT / 'tools/shaders/check_hlsl_structure.py')
        with tempfile.TemporaryDirectory(prefix='gr2-hlsl-') as tmp:
            root = Path(tmp)
            checker.SHADER_ROOT = root
            (root / 'roots.hlsli').write_text(
                'cbuffer ArenaConstants:register(b0) {uint table;};\n')
            (root / 'layout.hlsli').write_text('#include "roots.hlsli"\n')
            stage = root / 'stage.vert.hlsl'
            stage.write_text('#include "layout.hlsli"\nArenaRef ref;\n')
            self.assertEqual(checker.check_file(stage), [])
            stage.write_text('#include "layout.hlsli"\nArenaRef ref;\n'
                             'cbuffer Duplicate:register(b0) {uint other;};\n')
            self.assertTrue(any('both bind b0' in p for p in checker.check_file(stage)))
            stage.write_text('ArenaRef ref;\n')
            self.assertTrue(any('no ArenaConstants' in p for p in checker.check_file(stage)))

    def test_map_aslr_and_other_modules(self):
        script = module('symbolicate', ROOT / 'tools/symbolicate_crash.py')
        text = '''Preferred load address is 0000000140000000
 0001:00000000 ?Boot@@YAXXZ 0000000140001000 f boot.obj
 0001:00000100 ?Draw@@YAXXZ 0000000140001100 f draw.obj
'''
        crash = '''FIRST_CHANCE module_base=0x00007ff700000000 rip=0x00007ff700001105 rva=+0x1105
frame[00] rip=0x00007ff700001105 image=0x00007ff700000000 rva=+0x1105
frame[01] rip=0x00007ff800001105 image=0x00007ff800000000 rva=+0x1105
frame[02] rip=0x0000000100000000 JIT/guest-or-leaf
'''
        resolved = list(script.resolve(text, crash))
        self.assertIn('?Draw@@YAXXZ+0x5', resolved[0])
        self.assertIn('?Draw@@YAXXZ+0x5', resolved[1])
        self.assertNotIn('=>', resolved[2])
        self.assertNotIn('=>', resolved[3])
        with self.assertRaises(ValueError): script.load_map('empty')

    def test_batch2_scene_and_stage_contracts(self):
        shaders = ROOT / 'src/graphics/gr2port_d3d12/shaders'
        common = (shaders / 'common/batch2_scene.hlsli').read_text()
        # Scalar arrays are std430 packed, not cbuffer-spaced; maps begin at 320.
        for fragment in ['v.normal_scale[0] = asfloat(buffer.Load(ref.offset + 192u))',
                         'v.normal_scale[3] = asfloat(buffer.Load(ref.offset + 204u))',
                         'v.color_map[0] = buffer.Load(ref.offset + 320u)',
                         'v.normal_map[0] = buffer.Load(ref.offset + 336u)']:
            self.assertIn(fragment, common)
        scene = (shaders / 'common/scene.hlsli').read_text()
        for name, value in [('Layered',1),('Gradation',2),('Layers',4),('Gem',8)]:
            self.assertIn(f'Material{name} = {value}u;', scene)
        # All world stages share byte-identical b1 roots and integer interpolation.
        import re
        vertex = (shaders / 'world.vert.hlsl').read_text()
        pixel = (shaders / 'common/world_surface.hlsli').read_text()
        root = r'cbuffer WorldRoot : register\(b1\) \{(.*?)\};'
        self.assertEqual(re.search(root, vertex, re.S)[1], re.search(root, pixel, re.S)[1])
        self.assertIn('nointerpolation uint draw_index : TEXCOORD5', vertex)
        self.assertIn('nointerpolation uint draw_index : TEXCOORD5', pixel)
        self.assertIn('GetDimensions(uint(mip), w, h, levels)', common)

    def test_detile_shader_address_functions_and_host_guards(self):
        # Compile the actual HLSL address arithmetic as portable C++, not a
        # second implementation of it. Test analytic microtile mappings and
        # macro address bijections, including both P8 configurations and P2.
        shader = (ROOT / 'src/graphics/gr2port_d3d12/shaders/detile.comp.hlsl').read_text()
        code = shader[shader.index('#define BITS_PER_PIXEL'):shader.index('[numthreads')]
        with tempfile.TemporaryDirectory(prefix='gr2-detile-') as tmp:
            cpp = Path(tmp) / 'test.cpp'
            defines = '\n'.join('#define g_' + n + ' p.' + n for n in
                ['pitch','height','depth','texel_count','bytes','micro_mode','thickness','samples',
                 'array_mode','pipe_config','bank_width','bank_height','num_banks','tile_split','macro_aspect','bank_swizzle'])
            cpp.write_text('''#include <algorithm>
#include <bit>
#include <cassert>
#include <cstdint>
#include <set>
#include "graphics/gr2port_d3d12/detile.h"
#include "graphics/gr2port_d3d12/shader_batch_layout.h"
using namespace Gr2Port::D3D12;
using uint = std::uint32_t;
using std::min; using std::max;
uint firstbithigh(uint x) { return 31u - std::countl_zero(x); }
DetileConstants p;
''' + defines + '\n' + code + '''
int main() {
    using namespace ShaderBatch;
    for (uint width : {1u,15u,16u,17u,64u,1920u,16384u}) {
        auto footprint=Rgba32Scratch({width,3});
        assert(footprint.row_pitch%256==0);
        assert(footprint.row_pitch>=width*16);
        assert(footprint.bytes==std::uint64_t(footprint.row_pitch)*3);
        assert(footprint.row_pitch-width*16<256);
    }
    assert(Rgba32Scratch({0,3}).bytes==0);
    assert(Rgba32Scratch({1,0}).bytes==0);
    assert(Rgba32Scratch({16385,1}).bytes==0);
    assert(Rgba32Scratch({1,16385}).bytes==0);
    DetileTextures textures{1,2,0,0};
    for (uint bytes : {1u,2u,4u,8u,12u,16u}) {
        p = {16,16,1,256,bytes,1,1,1,2,0,1,1,2,256,1,0};
        assert(ValidateDetile(p,textures));
        for (uint y=0; y<16; ++y) for (uint x=0; x<16; ++x) {
            uint morton=0;
            for (uint b=0; b<3; ++b) morton |= ((x>>b)&1u)<<(b*2) | ((y>>b)&1u)<<(b*2+1);
            const uint expected = (((y/8)*2+x/8)*64+morton)*bytes;
            assert(SourceOffset(y*16+x)==expected);
        }
    }
    for (uint pipe : {0u,10u,12u}) for (uint banks : {2u,4u,8u,16u})
    for (uint bytes : {1u,2u,4u,8u,16u}) for (uint mode : {0u,1u}) {
        const uint pipes=pipe==0?2:8;
        const uint padding = bytes < 4 ? 4 / bytes : 1;
        p = {8*pipes,8*banks*padding,1,64*pipes*banks*padding,bytes,mode,1,1,4,pipe,1,1,banks,256,1,0};
        assert(ValidateDetile(p,textures));
        std::set<uint> offsets;
        for (uint texel=0; texel<p.texel_count; ++texel) {
            uint offset=SourceOffset(texel);
            assert(offset < p.texel_count*bytes);
            assert(offset%bytes==0);
            assert(offsets.insert(offset).second);
        }
    }
    p.samples=2; assert(!ValidateDetile(p,textures));
    p.samples=1; p.thickness=4; assert(!ValidateDetile(p,textures));
    p.thickness=1; p.array_mode=5; assert(!ValidateDetile(p,textures));
    return 0;
}
''')
            exe = Path(tmp) / 'test'
            subprocess.run([os.environ.get('CXX', 'g++'), '-std=c++20', '-Isrc', str(cpp),
                            'src/graphics/gr2port_d3d12/detile_layout.cpp', '-o', str(exe)], check=True)
            subprocess.run([str(exe)], check=True)

    @staticmethod
    def audit_winrt_implements_sources(sources):
        import re
        clean_map = {}
        implements_types = set()
        for label, raw in sources.items():
            no_block = re.sub(r'/\*.*?\*/', '', raw, flags=re.S)
            no_line = re.sub(r'//[^\n]*', '', no_block)
            cleaned = re.sub(r'L?"(?:\\.|[^"\\])*"', '""', no_line)
            clean_map[label] = cleaned
            for m in re.finditer(r'\bwinrt::implements\s*<\s*([A-Za-z_]\w*)\b', cleaned):
                implements_types.add(m.group(1))

        problems = []
        for label, cleaned in clean_map.items():
            for cls in sorted(implements_types):
                if re.search(rf'\b{cls}\s*\{{', cleaned):
                    problems.append(f'{label}: stack/aggregate construction {cls}{{...}} is forbidden; use winrt::make<{cls}>()')
                if re.search(rf'\bnew\s+{cls}\b', cleaned):
                    problems.append(f'{label}: raw new {cls} is forbidden; use winrt::make<{cls}>()')
                if re.search(rf'\b{cls}\s+[A-Za-z_]\w*\s*(?:[;=(]|\{{)', cleaned):
                    problems.append(f'{label}: stack/value instance of winrt::implements type {cls} is forbidden; use winrt::make<{cls}>()')
            for m in re.finditer(r'\bCoreApplication::Run\s*\((.*?)\)\s*;', cleaned, flags=re.S):
                arg = m.group(1).strip()
                if 'winrt::make<' not in arg:
                    problems.append(f'{label}: CoreApplication::Run({arg}) must pass winrt::make<...>()')
        return implements_types, problems

    def test_uwp_implements_heap_and_manifest_activation(self):
        sources = {}
        for ext in ('*.cpp', '*.h'):
            for p in (ROOT / 'src').rglob(ext):
                text = p.read_text(encoding='utf-8', errors='ignore')
                if 'winrt::implements' in text or 'CoreApplication::Run' in text:
                    sources[p.relative_to(ROOT).as_posix()] = text
        found_types, problems = self.audit_winrt_implements_sources(sources)
        self.assertEqual(found_types, {'GameView', 'GameViewSource', 'AppActivationFactory'})
        self.assertEqual(problems, [])

        # Synthetic positive + negative regression cases for the static guard.
        _, ok = self.audit_winrt_implements_sources({
            'ok.cpp': (
                'struct S : winrt::implements<S, IFrameworkViewSource> {};\n'
                'void f() { CoreApplication::Run(winrt::make<S>()); }\n'
            ),
        })
        self.assertEqual(ok, [])
        for bad_snippet in [
            'struct S : winrt::implements<S, IFrameworkViewSource> {};\nvoid f() { CoreApplication::Run(S{}); }\n',
            'struct S : winrt::implements<S, IFrameworkViewSource> {};\nvoid f() { S stack_obj; CoreApplication::Run(stack_obj); }\n',
            'struct S : winrt::implements<S, IFrameworkViewSource> {};\nvoid f() { auto* p = new S(); }\n',
        ]:
            _, bad = self.audit_winrt_implements_sources({'bad.cpp': bad_snippet})
            self.assertTrue(bad, bad_snippet)

        manifest_res = subprocess.run(
            ['python3', str(ROOT / 'tools/ci/check_uwp_manifest.py')],
            capture_output=True, text=True,
        )
        self.assertEqual(manifest_res.returncode, 0, manifest_res.stdout + manifest_res.stderr)

        includes_res = subprocess.run(
            ['python3', str(ROOT / 'tools/ci/check_winrt_includes.py')],
            capture_output=True, text=True,
        )
        self.assertEqual(includes_res.returncode, 0, includes_res.stdout + includes_res.stderr)


if __name__ == '__main__':
    unittest.main()
