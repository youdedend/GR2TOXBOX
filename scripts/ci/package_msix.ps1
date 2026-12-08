<#
.SYNOPSIS
    Stages, packs and signs the Xbox Series X|S UWP package.

.DESCRIPTION
    Takes the compiled GR2port.exe from a WindowsStore CMake build, stages it with
    the manifest, assets and runtime DLLs into the MSIX layout, compiles the
    resource index with makepri, packs with makeappx, signs with signtool, and
    emits the bundle the user downloads (.msix + .cer + QUICKSTART-XBOX.txt).

    Every step fails the job on error: a partially signed or wrongly staged
    package is worse than no package, because it installs and then crashes.
#>
# SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
# SPDX-License-Identifier: GPL-2.0-or-later
param(
    [string]$BuildDir = "build-uwp",
    [string]$ExeName = "GR2port.exe",
    [string]$StageDir = "xbox-package/staging",
    [string]$OutDir = "xbox-package/out",
    [string]$PackageName = "GR2port-XboxSeriesXS-UWP_x64",
    [string]$Version = "1.0.0.0",
    [string]$SigningDir = "xbox-package/signing"
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"


function Find-SdkTool([string]$name) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $roots = @(
        "${env:ProgramFiles(x86)}\Windows Kits\10\bin",
        "$env:ProgramFiles\Windows Kits\10\bin"
    )
    foreach ($root in $roots) {
        if (-not (Test-Path $root)) { continue }
        $found = Get-ChildItem -Path $root -Recurse -Filter $name -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match '\\x64\\' } |
            Sort-Object FullName -Descending | Select-Object -First 1
        if ($found) { return $found.FullName }
    }
    throw "$name was not found. Install the Windows 10/11 SDK (10.0.22621 or newer)."
}

# ---------------------------------------------------------------------------
# 1. Locate the executable
# ---------------------------------------------------------------------------
$exe = Get-ChildItem -Path $BuildDir -Recurse -Filter $ExeName -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $exe) {
    Write-Error "No $ExeName under '$BuildDir'. The WindowsStore CMake build must run first."
}
Write-Host "Staging $($exe.FullName)"

# ---------------------------------------------------------------------------
# 2. Stage the MSIX layout
# ---------------------------------------------------------------------------
if (Test-Path $StageDir) { Remove-Item -Recurse -Force $StageDir }
New-Item -ItemType Directory -Force -Path $StageDir | Out-Null
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

Copy-Item $exe.FullName (Join-Path $StageDir $ExeName)

# Manifest: stamp the build version onto the package Identity, and only there.
#
# A blanket -replace on Version="d.d.d.d" rewrites every Version attribute in the
# file, and there is a second one: TargetDeviceFamily's MinVersion. That left the
# generated manifest declaring MinVersion="0.1.0.0" -- not a valid OS version --
# which makeappx accepts and the package then refuses to install, so the failure
# would have looked like a signing problem on the console rather than a manifest
# bug here. Anchoring on the Identity element is what keeps the two apart.
# A package version is four 16-bit fields, and anything outside that makes
# makeappx fail with a message about the manifest rather than about the version.
if ($Version -notmatch '^\d{1,5}\.\d{1,5}\.\d{1,5}\.\d{1,5}$') {
    throw "Version '$Version' is not a quad-dotted package version (each field 0-65535)."
}
foreach ($field in $Version -split '\.') {
    if ([int]$field -gt 65535) {
        throw "Version '$Version' has a field above 65535, which a package version cannot express."
    }
    if ([int]$field -ne 0 -and $field -match '^0\d') {
        throw "Version '$Version' has a leading zero in a field, which makeappx rejects."
    }
}

$manifest = Get-Content "uwp/Package.appxmanifest" -Raw
$stamped = $manifest -replace '(?s)(<Identity\b[^>]*?\bVersion=")\d+\.\d+\.\d+\.\d+(")', "`${1}$Version`${2}"
if ($stamped -eq $manifest -and $manifest -notmatch '<Identity\b[^>]*?\bVersion=') {
    throw "Package.appxmanifest has no Identity Version to stamp; the manifest layout changed."
}
$manifest = $stamped
Set-Content -Path (Join-Path $StageDir "AppxManifest.xml") -Value $manifest -Encoding utf8

# Visual assets.
Copy-Item -Recurse "uwp/Assets" (Join-Path $StageDir "Assets")
Copy-Item "src/graphics/gr2port_d3d12/uwp/default_backdrop.png" (Join-Path $StageDir "Assets/default_backdrop.png")

# Runtime DLLs: everything next to the executable that the package needs. The
# UWP CRT and the packaged dependencies come from the CMake install layout.
$dlls = Get-ChildItem -Path $exe.Directory -Filter *.dll -ErrorAction SilentlyContinue
foreach ($dll in $dlls) {
    Write-Host "  + $($dll.Name)"
    Copy-Item $dll.FullName (Join-Path $StageDir $dll.Name)
}
Write-Host "Packaged DLLs: $($dlls.Name -join ', ')"

# A packaged app cannot load loose DLLs from outside its package, so a DLL that
# turns up beside the executable and is not staged is a dependency that will fail
# at load on the console with nothing but a missing-import in the event log. The
# allow-list is what the build is expected to produce; anything else is either a
# new dependency that has to be staged deliberately or a build directory that has
# picked up a stray toolchain DLL.
$known = @("dxcompiler.dll", "dxil.dll", "openal32.dll", "avcodec-*.dll",
           "avformat-*.dll", "avutil-*.dll", "swresample-*.dll", "swscale-*.dll",
           "zlib*.dll", "libz*.dll")
$unexpected = @($dlls | Where-Object {
    $name = $_.Name
    -not ($known | Where-Object { $name -like $_ })
} | ForEach-Object { $_.Name })
if ($unexpected.Count -gt 0) {
    # Warn rather than fail: a legitimate new dependency must not need a script
    # edit to ship, but it must be visible in the log when a load fails later.
    Write-Warning "These DLLs are staged but are not in the expected set: $($unexpected -join ', ')."
    Write-Warning "If they are a real dependency, add them to the allow-list in package_msix.ps1."
}

# Optional data folders the renderer reads at runtime.
foreach ($extra in @("shaders", "userdata")) {
    $src = Join-Path $exe.Directory $extra
    if (Test-Path $src) { Copy-Item -Recurse $src (Join-Path $StageDir $extra) }
}

# The user-facing quick start ships inside the bundle, not inside the package.
Copy-Item "docs/QUICKSTART-XBOX.txt" (Join-Path $OutDir "QUICKSTART-XBOX.txt")
# A nested optional data directory must not accidentally bloat the sideload.
Get-ChildItem $StageDir -Recurse -File -Include *.pdb,*.map | Remove-Item -Force

# ---------------------------------------------------------------------------
# 2b. The AppContainer import audit
# ---------------------------------------------------------------------------
# A packaged app may only call the onecore surface. The linker does not enforce
# that, and with the static CRT (/MT) there is a specific way to get it wrong: the
# desktop static CRT archives (libvcruntime/libucrt) pull in kernel32 direct
# imports -- TlsAlloc, GetModuleHandleW, InitializeCriticalSectionAndSpinCount,
# LCMapStringW -- where the store variants go through the API set. The package
# still packs and installs; the title then dies on the console at start-up with
# nothing but an exception code.
#
# So ask dumpbin and check. This runs before makepri and makeappx: a binary that
# cannot start is worth failing on now, not after signing.
$dumpbin = Find-SdkTool "dumpbin.exe"
$exePath = Join-Path $StageDir $ExeName
$importsLog = Join-Path $StageDir "imports.txt"
& $dumpbin /nologo /imports $exePath | Out-File -FilePath $importsLog -Encoding utf8
python tools/ci/check_uwp_imports.py --exe $ExeName --imports-file $importsLog
if ($LASTEXITCODE -ne 0) {
    throw ("$ExeName imports APIs a packaged app may not call. The static CRT is " +
           "the usual cause on a /MT build: see tools/ci/check_uwp_imports.py.")
}
Write-Host "::notice title=Actual UWP binary import audit passed::$ExeName; dumpbin /imports checked by tools/ci/check_uwp_imports.py"
Remove-Item -Force $importsLog

# ---------------------------------------------------------------------------
# 2c. The CRT dependency, if the build links the dynamic CRT
# ---------------------------------------------------------------------------
# With the static CRT (/MT) the executable carries its own runtime and the package
# needs nothing else. With the dynamic CRT (/MD) it needs the Microsoft Visual C++
# Runtime framework appx, and both halves have to be present or the title installs
# and dies at launch with 0xc0000135:
#
#   * <PackageDependency Name="Microsoft.VCLibs.140.00"> in the manifest, so the
#     console knows the dependency before it starts the app;
#   * Microsoft.VCLibs.x64.14.00.appx beside the .msix in the bundle, because Xbox
#     Device Portal uploads a package and its dependencies in the same dialog --
#     one install, dependencies first, no separate trip to a Store.
#
# Whether it is needed is read from the manifest rather than assumed: the manifest
# is the thing that has to declare it, and makeappx validates that declaration
# against the package.
$manifestPath = Join-Path $StageDir "AppxManifest.xml"
$needsVclibs = (Get-Content $manifestPath -Raw) -match 'Microsoft\.VCLibs'
if ($needsVclibs) {
    # The ExtensionSDK layout, newest installed version first. The appx is an x64
    # framework package; the x86 and ARM ones are not usable here.
    $sdkRoots = @(
        "${env:ProgramFiles(x86)}\Microsoft SDKs\Windows Kits\10\ExtensionSDKs",
        "$env:ProgramFiles\Microsoft SDKs\Windows Kits\10\ExtensionSDKs"
    )
    $vclibsAppx = $null
    foreach ($root in $sdkRoots) {
        if (-not (Test-Path $root)) { continue }
        $vclibsAppx = Get-ChildItem -Path $root -Recurse -Filter "Microsoft.VCLibs.x64.14.00.appx" `
            -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending | Select-Object -First 1
        if ($vclibsAppx) { break }
    }
    if (-not $vclibsAppx) {
        throw ("The manifest declares a Microsoft.VCLibs dependency but no " +
               "Microsoft.VCLibs.x64.14.00.appx was found under the ExtensionSDKs " +
               "directory. Either install the 'Microsoft Visual C++ Runtime' " +
               "extension SDK, or switch the UWP build back to the static CRT " +
               "(CMAKE_MSVC_RUNTIME_LIBRARY=MultiThreaded).")
    }
    Write-Host "Bundling CRT dependency: $($vclibsAppx.FullName)"
    Copy-Item $vclibsAppx.FullName (Join-Path $OutDir "Microsoft.VCLibs.x64.14.00.appx")
} else {
    Write-Host "No Microsoft.VCLibs dependency: the executable links the static CRT."
}

# ---------------------------------------------------------------------------
# 3. Resource index (makepri)
# ---------------------------------------------------------------------------
$makepri = Find-SdkTool "makepri.exe"
# Resolve the staging directory before changing into it. Everything below runs
# with the staging directory as the working directory, so a relative $StageDir
# would resolve against itself -- Join-Path $StageDir 'AppxManifest.xml' from
# inside the staging directory produces
# staging\staging\AppxManifest.xml, and the only symptom is a "cannot find path"
# from whichever line reads it first.
$StageFull = (Resolve-Path $StageDir).Path
Push-Location $StageFull
try {
    # /dq is a single *default* qualifier set, not a list of languages.
    #
    # Two things make this easy to get wrong, and both were wrong here first:
    #
    #   * a qualifier is a token of the form <dimension>-<value>, so the language
    #     qualifier is 'lang-en-US', not 'en-US'. A bare language tag is not a
    #     qualifier token and makepri createconfig rejects it outright.
    #   * within one set, qualifiers are separated by underscores
    #     (lang-en-US_scale-100), and separators are for *different* dimensions.
    #     There is exactly one default language, so a comma-separated list of
    #     languages is never valid here.
    #
    # The manifest is what tells 'makepri new' the full set of languages the
    # package supports; /dq only says which one is the default. So the primary
    # language from the manifest is the right input, and the rest of the list does
    # not belong on this command line.
    $manifestXml = [xml](Get-Content (Join-Path $StageFull "AppxManifest.xml") -Raw)
    $languages = @($manifestXml.Package.Resources.Resource |
        ForEach-Object { $_.Language } | Where-Object { $_ })
    if ($languages.Count -eq 0) { $languages = @("en-US") }
    $primary = $languages[0]
    $parts = $primary -split '-'
    if ($parts.Count -eq 2) { $primary = "$($parts[0])-$($parts[1].ToUpper())" }
    $defaultQualifiers = "lang-$primary"
    Write-Host "Default qualifier set: $defaultQualifiers (manifest languages: $($languages -join ', '))"
    # Not piped to Out-Null: when makepri refuses a qualifier it says so, and that
    # sentence is the whole diagnosis. Discarding it left "makepri createconfig
    # failed (1)" and no reason.
    & $makepri createconfig /cf priconfig.xml /dq $defaultQualifiers /o
    if ($LASTEXITCODE -ne 0) {
        throw "makepri createconfig failed ($LASTEXITCODE) for qualifiers '$defaultQualifiers'"
    }
    & $makepri new /pr . /cf priconfig.xml /of resources.pri /in AppxManifest.xml /o
    if ($LASTEXITCODE -ne 0) { throw "makepri new failed ($LASTEXITCODE)" }
    Remove-Item -Force priconfig.xml
} finally {
    Pop-Location
}
if (-not (Test-Path (Join-Path $StageFull "resources.pri"))) {
    throw "resources.pri was not produced."
}

# ---------------------------------------------------------------------------
# 4. Pack (makeappx)
# ---------------------------------------------------------------------------
$makeappx = Find-SdkTool "makeappx.exe"
$msixPath = Join-Path $OutDir "$PackageName.msix"
& $makeappx pack /d $StageDir /p $msixPath /o
if ($LASTEXITCODE -ne 0) { throw "makeappx pack failed ($LASTEXITCODE)" }
Write-Host "Packed $msixPath ($([math]::Round((Get-Item $msixPath).Length / 1MB, 1)) MiB)"

# ---------------------------------------------------------------------------
# 5. Sign (signtool)
# ---------------------------------------------------------------------------
$signtool = Find-SdkTool "signtool.exe"
$pfx = Join-Path $SigningDir "GR2port-XboxDevMode.pfx"
if (-not (Test-Path $pfx)) { throw "Signing certificate not found at $pfx" }
$password = $env:GR2_PFX_PASSWORD
if (-not $password) { throw "GR2_PFX_PASSWORD is not set" }

# Sign without a timestamp server.
#
# A timestamp is not needed here and costs the job. The timestamp only says "this
# signature was made before the certificate expired", which matters for a
# long-lived signature on something a stranger will verify years later. This
# package is signed by a Dev Mode certificate that the user installs on their own
# console moments before sideloading it, so the RFC 3161 round trip buys nothing.
#
# It does cost something: /tr has no timeout of its own, so if the timestamp
# authority is unreachable from the runner signtool sits on the socket until the
# job's timeout expires. That is exactly what happened -- the packaging step ran
# for 87 minutes with no output before it was killed.
& $signtool sign /fd SHA256 /f $pfx /p $password $msixPath
if ($LASTEXITCODE -ne 0) { throw "signtool sign failed ($LASTEXITCODE)" }
# Pin the signer to the PFX and shipped CER before temporarily trusting it.
# PowerShell maps CERT_E_UNTRUSTEDROOT to UnknownError on some runner images;
# accepting that generic status would also accept genuinely broken signatures.
# Instead, install ONLY the pinned public certificate in this ephemeral runner's
# LocalMachine Root store (the hosted CI runner is elevated), verify with signtool and Authenticode, then remove it.
$pfxCert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    (Resolve-Path $pfx).Path, $password, 'EphemeralKeySet')
$expectedThumb = $pfxCert.Thumbprint
$pfxCert.Dispose()
$cerPath = Join-Path $SigningDir "GR2port-XboxDevMode.cer"
$cerCert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    (Resolve-Path $cerPath).Path)
if ($cerCert.Thumbprint -ne $expectedThumb) {
    $cerCert.Dispose()
    throw "The shipped .cer does not match the signing PFX ($expectedThumb)."
}
$store = [System.Security.Cryptography.X509Certificates.X509Store]::new('Root', 'LocalMachine')
$addedTrust = $false
try {
    $store.Open([System.Security.Cryptography.X509Certificates.OpenFlags]::ReadWrite)
    $existing = $store.Certificates.Find(
        [System.Security.Cryptography.X509Certificates.X509FindType]::FindByThumbprint,
        $expectedThumb, $false)
    if ($existing.Count -eq 0) {
        # CurrentUser root writes can open a Windows security-consent dialog.
        # The elevated hosted runner's machine store has no interactive consent.
        Write-Host "::notice title=Signing verification progress::Adding pinned temporary machine trust anchor"
        $store.Add($cerCert)
        $addedTrust = $true
        Write-Host "::notice title=Signing verification progress::Temporary trust anchor added"
    }
    Write-Host "::notice title=Signing verification progress::Checking package digest and signer with signtool"
    $verifyOutput = (& $signtool verify /pa /v $msixPath 2>&1 | Out-String)
    if ($LASTEXITCODE -ne 0) { throw "signtool signature verification failed: $verifyOutput" }
    $packageCert = Get-AuthenticodeSignature -FilePath $msixPath
    if ($packageCert.Status -ne 'Valid' -or -not $packageCert.SignerCertificate) {
        throw "Authenticode verification failed: $($packageCert.Status) $($packageCert.StatusMessage)"
    }
    if ($packageCert.SignerCertificate.Thumbprint -ne $expectedThumb) {
        throw "Package signer does not match the pinned PFX/CER ($expectedThumb)."
    }
    Write-Host "::notice title=Signed MSIX verified::signtool /pa /v passed; Authenticode Valid; PFX/CER/signer thumbprints match $expectedThumb"
} finally {
    if ($addedTrust) { $store.Remove($cerCert) }
    $store.Close()
    $cerCert.Dispose()
}

# ---------------------------------------------------------------------------
# 6. Bundle
# ---------------------------------------------------------------------------
# The downloadable bundle carries exactly what a console needs and nothing else:
# the signed .msix, the .cer that signs it, any framework dependency package the
# manifest requires, and the quickstart. Symbols, maps and the symbolication
# helper are published as their own CI artifacts -- they are for reading a crash
# log, not for sideloading, and they made every download several times larger.
#
# The required dependencies are the VCLibs framework packages inside the .msix:
# the console must already have them, and a sideload that fails on a missing
# framework is indistinguishable from a broken package.
$dependencyPackages = @(Get-ChildItem $OutDir -File -Filter "*.appx" -ErrorAction SilentlyContinue)
Copy-Item (Join-Path $SigningDir "GR2port-XboxDevMode.cer") $OutDir

$bundleDir = Join-Path $OutDir "GR2port-XboxSeriesXS-UWP"
if (Test-Path $bundleDir) { Remove-Item -Recurse -Force $bundleDir }
New-Item -ItemType Directory -Force -Path $bundleDir | Out-Null
$bundleFiles = @(
    (Join-Path $OutDir (Split-Path $msixPath -Leaf)),
    (Join-Path $OutDir "GR2port-XboxDevMode.cer"),
    (Join-Path $OutDir "QUICKSTART-XBOX.txt")
) + ($dependencyPackages | ForEach-Object { $_.FullName })
foreach ($file in $bundleFiles) {
    if (-not (Test-Path $file)) { throw "Missing from the release bundle: $file" }
    Copy-Item $file $bundleDir
}
$zipPath = Join-Path "xbox-package" "GR2port-XboxSeriesXS-UWP.zip"
if (Test-Path $zipPath) { Remove-Item -Force $zipPath }
Compress-Archive -Path "$bundleDir/*" -DestinationPath $zipPath -Force

# Prove the bundle is what this comment says it is. A .pdb or .map inside the
# download is the regression this guards.
Add-Type -AssemblyName System.IO.Compression.FileSystem
$bundleArchive = [IO.Compression.ZipFile]::OpenRead((Resolve-Path $zipPath))
try {
    $bundleEntries = @($bundleArchive.Entries | ForEach-Object { $_.FullName })
} finally {
    $bundleArchive.Dispose()
}
$unexpected = @($bundleEntries | Where-Object { $_ -match '\.(pdb|map)$' -or $_ -eq 'symbolicate_crash.py' })
if ($unexpected.Count -gt 0) {
    throw "The release bundle must not carry debug symbols: $($unexpected -join ', ')"
}
Write-Host "::notice title=Release bundle::$($bundleEntries -join ', ')"

Write-Host "Bundle: $zipPath"
Get-ChildItem $OutDir -File | ForEach-Object { Write-Host "  $($_.Name)  $($_.Length) bytes" }
