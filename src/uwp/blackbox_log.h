// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once
#include <cstddef>
#include <cstdint>
#include <memory>
struct ID3D12Device;
namespace spdlog { namespace sinks { class sink; } }
namespace Gr2Port::Blackbox {
// Call once, before SDL/D3D12. Files remain open until process exit so the crash
// path never races a closed/reused handle. Does not reserve or commit guest RAM.
void Initialize() noexcept;
// UWP has no public VEH API. This legal SEH boundary logs faults escaping the
// callback and continues exception search; it neither handles nor hides them.
// Only the current thread/callback is covered (not arbitrary worker threads).
void RunGuarded(void (*callback)(void*), void* context);
void Write(const char* text, std::size_t size, bool flush = false) noexcept;
/// Forces both log files to disk (`FlushFileBuffers`) without writing a line.
/// This is what the device-hang path calls before ending the process: a log that
/// is still in the file cache when `TerminateProcess` runs is a log with the last
/// and most interesting lines missing.
void Flush() noexcept;
void Milestone(const char* text) noexcept;
void RecordHresultException(const char* stage, std::int32_t hr, const char* message) noexcept;
void RecordException(const char* stage, const char* message) noexcept;
// Called when a user-selected game folder becomes available. Normal-thread only.
void SetGameRoot(const wchar_t* path) noexcept;
void ProbeUsb() noexcept;
void RecordGuestArena(const void* base, std::uint64_t size, bool success) noexcept;
void Frame(std::uint64_t frame) noexcept;
void Pass(std::uint32_t pass) noexcept;
void Pso(std::uint64_t hash) noexcept;
void PsoCreated(std::uint64_t hash) noexcept;
#if defined(GR2_XBOX_UWP)
// Persist a compact frame, submission, pipeline and memory snapshot.
void Snapshot(const char* stage) noexcept;
// Cold pipeline creation only, not cache hits or per-draw bindings.
void PipelineCreation(const char* kind, bool begin, std::uint64_t hash,
                      std::uint64_t bytecode_bytes, std::int32_t hr = 0) noexcept;
#endif
/// One `ExecuteCommandLists`, recorded into the 128-entry CPU submit ring
/// (landmine #22). Lock-free, allocation-free and relaxed: DRED is off by default
/// on the console, so this ring is the breadcrumb trail a `DEVICE_HUNG` is read
/// from. `queue` is 0 for the graphics queue, non-zero for compute.
void RecordSubmit(std::uint64_t frame, std::uint64_t fence, std::uint32_t queue) noexcept;
/// Writes the ring to the boot log, oldest first. Called on the device-hang path
/// immediately before `Flush()`, never from the exception handler.
void DumpSubmitRing() noexcept;
// How many pipeline states have been created this run. Atomic and lock-free, so
// it can be read from the frame loop while a worker thread creates them.
std::uint64_t PsoCount() noexcept;
std::shared_ptr<spdlog::sinks::sink> MakeSink();
}
// Safe on the ordinary error path, not called from the exception handler.
void BlackboxRecordDeviceRemoved(ID3D12Device* device) noexcept;
