/* dev_shim.h: forced into device compiles. __dp4a in the toolkit's headers calls a helper nvcc provides itself;
   clang doesn't, so it is defined here with PTX's dp4a instruction (PTX ISA, public docs). Signature as clang's
   PTX declares the call: three 32-bit values in, one out. */
#pragma once
#if defined(__CUDA_ARCH__)
extern "C" __attribute__((device)) int __nv_idp4a_s_s_impl(int a, int b, int c) {
    int r; asm("dp4a.s32.s32 %0, %1, %2, %3;" : "=r"(r) : "r"(a), "r"(b), "r"(c)); return r;
}
#endif
