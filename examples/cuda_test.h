/* cuda_test.h: what a .cu test needs from a CUDA header, written by hand for building tests with clang alone (no
   NVIDIA headers): the attribute macros clang knows, dim3/uint3, the launch hook and the Runtime API (cudart.h).
   threadIdx and friends are clang's own (__clang_cuda_builtin_vars.h, Apache-2.0 WITH LLVM-exception). */
#pragma once
#include <stddef.h>
#define __host__ __attribute__((host))
#define __device__ __attribute__((device))
#define __global__ __attribute__((global))
#define __shared__ __attribute__((shared))
#define __constant__ __attribute__((constant))
struct uint3 { unsigned x, y, z; };
struct dim3 {
  unsigned x, y, z;
  __host__ __device__ constexpr dim3(unsigned x = 1, unsigned y = 1, unsigned z = 1) : x(x), y(y), z(z) {}
  __host__ __device__ constexpr dim3(uint3 v) : x(v.x), y(v.y), z(v.z) {}
};
#define JACKET_DIM3_DEFINED
#define jacket_dim3 dim3
#include "cudart.h"
extern "C" unsigned __cudaPushCallConfiguration(dim3 grid, dim3 block, size_t shared = 0, void *stream = 0);
extern "C" cudaError_t cudaLaunchKernel(const void *func, dim3 grid, dim3 block, void **args, size_t shared, cudaStream_t stream);
#include <__clang_cuda_builtin_vars.h>
