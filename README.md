# Jacket SDK

Build CUDA programs for Apple silicon Macs with LLVM's clang, no NVIDIA toolkit needed to compile. They run on an
NVIDIA eGPU with [Jacket](https://getjacket.app).

The SDK has no CUDA implementation. A program built with it calls NVIDIA's own libraries, unmodified, which
Jacket loads on the user's Mac. The SDK only gets each call there:

- `forward/`: makes a Mac library (`libcuda.dylib`, `libcudart.dylib`, ...) from the names your program imports.
  Each function forwards its call, arguments as they are, to the function of the same name in NVIDIA's library.
  Your program stays as it is: no special signing or entitlements.
- `include/`: declarations of the APIs the examples use, written by hand from NVIDIA's public documentation.
  You can also compile against NVIDIA's own headers, downloaded from NVIDIA.
- `examples/`: a Driver API kernel launch, a call-cost benchmark, and a `<<<>>>` kernel built by clang alone.

## Build

```bash
brew install llvm
make
```

`make` builds the examples and their forwarding libraries into `out/`. Running them needs Jacket and an NVIDIA
card.

To make forwarding libraries for your own program:

```bash
bash forward/link.sh out/libcuda.dylib '^cu' libcuda.so.1 your_program.o
```

## Other programs

- `clang/`: what clang needs on the Mac to compile against NVIDIA's own CUDA headers (see its README).
- `ports/llama.cpp.sh`: llama.cpp's CUDA backend for the Mac. Build llama.cpp as usual with
  `-DBUILD_SHARED_LIBS=ON -DGGML_BACKEND_DL=ON -DGGML_METAL=OFF`, then
  `CUDA_PATH=/path/to/toolkit bash ports/llama.cpp.sh /path/to/llama.cpp /path/to/llama.cpp/build`.
  The toolkit folder holds NVIDIA's headers and libdevice (from NVIDIA's packages, downloaded on your Mac).

## Licence

MIT, see [LICENSE](LICENSE). NVIDIA's software is not part of the SDK and is not distributed with it; it is
used under NVIDIA's own licence on the user's machine.
