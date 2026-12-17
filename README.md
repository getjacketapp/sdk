# Jacket SDK

Build CUDA programs for Apple silicon Macs with LLVM's clang and NVIDIA's own headers (downloaded from NVIDIA onto
your Mac). They run on an NVIDIA eGPU with [Jacket](https://getjacket.app).

The SDK has no CUDA implementation. A program built with it calls NVIDIA's own libraries, unmodified, which
Jacket loads on the user's Mac. The SDK only gets each call there:

- `bin/`: `jacket-cc` (also as `nvcc`), the compiler driver (below).
- `forward/`: stubs for the names your program imports and the forwarder they call. Each function forwards its
  call, arguments as they are, to the function of the same name in NVIDIA's library. Your program stays as it
  is: no special signing or entitlements.
- `include/`: declarations of the APIs the examples use, written by hand from NVIDIA's public documentation.
  You can also compile against NVIDIA's own headers, downloaded from NVIDIA.
- `examples/`: a Driver API kernel launch, a call-cost benchmark, and a `<<<>>>` kernel built by clang alone.

## Compile CUDA code: `bin/nvcc`

`bin/jacket-cc` is a CUDA compiler driver built on LLVM's clang that takes nvcc's command line; `bin/nvcc` is the
same program under the name build systems look for. Point a build at it and it works as it would with nvcc:

```bash
brew install llvm
export CUDA_PATH=/path/to/toolkit      # NVIDIA's headers, nvvm/libdevice and Linux libraries, from NVIDIA's packages
cmake -B build -DGGML_CUDA=ON -DCMAKE_CUDA_COMPILER=/path/to/jacket-sdk/bin/nvcc     # llama.cpp, unchanged
bin/nvcc -O2 vector_add.cu -o vector_add                                            # or directly
```

- GPU code: for every card generation asked for (`-arch`, `-gencode`, CMake's `CUDA_ARCHITECTURES`; by default
  and for `native`, sm_80 to sm_120 plus PTX), packed into the object; at start the card's own is chosen. Machine
  code needs NVIDIA's nvJitLink run by Jacket (`JACKET_LXRUN`, `JACKET_ROOT`; no card needed); without it, PTX
  only, which NVIDIA's driver compiles when the program starts.
- Linking: stubs for the CUDA names the objects import, in place of NVIDIA's libraries, and
  `lib/libjacket-forward.dylib`, the one forwarder per process. Programs need no signing or entitlements.
- The toolkit version comes from `JACKET_CUDA_VERSION` or a `.jacket-cuda-version` file in the toolkit folder.
- Not yet: relocatable device code (`-rdc`), `.ptx`/`.cubin` inputs.

## Examples

```bash
make
```

`make` builds the examples into `out/`, with their own API declarations (no toolkit needed). Running them needs
Jacket and an NVIDIA card. For your own objects, `forward/link.sh` makes the stubs:

```bash
bash forward/link.sh out/my-fwd.o '^cu' libcuda.so.1 my_program.o
clang my_program.o out/my-fwd.o -o my_program -Llib -ljacket-forward -Wl,-rpath,$PWD/lib
```

`clang/` holds what clang needs on the Mac to compile against NVIDIA's own headers (see its README).

## Licence

MIT, see [LICENSE](LICENSE). NVIDIA's software is not part of the SDK and is not distributed with it; it is
used under NVIDIA's own licence on the user's machine.
