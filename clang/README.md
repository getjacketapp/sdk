# clang on the Mac with NVIDIA's CUDA headers

What LLVM's clang needs to compile CUDA code on macOS against the toolkit's own headers (downloaded from NVIDIA
onto your Mac; not part of the SDK). Pass `-I` to this folder, and force the two shims in:

- `mac_shim.h` (host side, `-include`): what macOS lacks or spells differently: `sem_timedwait` (CCCL's pthread
  code), a device-side `__assert_rtn` (macOS's `assert`, as clang gives Linux's `__assert_fail` one).
  Compile the host side without `NDEBUG`: CCCL redeclares `__assert_rtn` with the wrong arguments under it.
- `dev_shim.h` (device side, `-include`): `__nv_idp4a_s_s_impl`, which `__dp4a` in the toolkit's headers calls and
  nvcc provides itself; here it is PTX's `dp4a` instruction.
- `fallback/` (searched after the toolkit's own headers, `-idirafter`): stand-ins for headers a toolkit may lack.
  `curand_mtgp32_kernel.h` is empty (clang's CUDA wrapper includes this cuRAND header); `nvml.h` has the few NVML
  declarations programs name (ggml), written from NVIDIA's public NVML docs.

Clang also wants a `bin/` folder inside the toolkit folder (`--cuda-path`), even an empty one, and picks the old
launch API from the macOS SDK version unless the host side gets `-Xclang -target-sdk-version=12.8`.
