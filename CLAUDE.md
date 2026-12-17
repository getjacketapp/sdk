# Guidance for AI contributors

The Jacket SDK (github.com/getjacketapp/sdk, MIT; private until the owner makes it public): build CUDA programs
for Apple silicon Macs with LLVM's clang. They run on an NVIDIA eGPU through Jacket's core
(github.com/getjacketapp/jacket, private). Anyone may use the SDK to build arm64 macOS CUDA code.

## NVIDIA's files: never read (most important rule)

- Never open, read, print, grep, diff or parse NVIDIA's proprietary files: the CUDA toolkit's headers
  (`cuda.h`, `cuda_runtime_api.h`, `crt/*`, cuBLAS/cuFFT/... headers), its libraries and tools, the driver
  package, firmware. Not with cat/sed/grep/head/strings/nm/otool/objdump or any script, not "just one line".
- Never make anything from them: setup and build scripts only download them from NVIDIA onto the user's Mac and
  hand them to the compiler; no name lists, constants, stubs or code generated from their contents.
- Only NVIDIA code under an open-source licence may be read, after checking its licence file first: CCCL
  (Apache-2.0 with LLVM exceptions), CUTLASS (BSD-3-Clause), and others only once their licence is checked.
- API knowledge comes from NVIDIA's public documentation web pages and from open-source programs that call the
  APIs. The SDK's lists and headers are written by hand from those. If something needed isn't there, stop and
  ask the owner.
- Compile errors that point into an NVIDIA header: build with `-fno-caret-diagnostics` so its lines aren't
  printed, and work from the message and public docs.
- Nothing of NVIDIA's is committed or shipped here; nothing of Jacket's core either.

## Other rules

- MIT licence for everything here. Third-party code keeps its own licence, noted; no noncommercial licences.
- No "CUDA" or "PyTorch" in product or library names; wording is "CUDA runs here".
- Builds on GitHub's macOS runners without Jacket or a card; tests that need the card run on the owner's Mac.
- Python only for builds and tests.
- Commit to `main`. Push only after the owner has seen the change.
