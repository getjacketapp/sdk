/* dev_shim.h: forced into device compiles. __dp4a in the toolkit's headers calls a helper nvcc provides itself;
   clang doesn't, so it is defined here with PTX's dp4a instruction (PTX ISA, public docs). Signature as clang's
   PTX declares the call: three 32-bit values in, one out. */
#pragma once
#if defined(__CUDA_ARCH__)
extern "C" __attribute__((device)) int __nv_idp4a_s_s_impl(int a, int b, int c) {
    int r; asm("dp4a.s32.s32 %0, %1, %2, %3;" : "=r"(r) : "r"(a), "r"(b), "r"(c)); return r;
}
#endif

/* nvcc's atomic built-ins (CUDA C++ Programming Guide, "Atomic built-ins"; signatures from there): clang has none,
   so they map to clang's scoped atomics, which compile to the same PTX (ld.relaxed.gpu, atom.acq_rel.cta, ...).
   Orders take clang's own values; a cluster scope widens to the device scope, which is always correct. */
#if defined(__CUDA_ARCH__) && !defined(__NV_ATOMIC_RELAXED)
#define __NV_ATOMIC_RELAXED __ATOMIC_RELAXED
#define __NV_ATOMIC_CONSUME __ATOMIC_CONSUME
#define __NV_ATOMIC_ACQUIRE __ATOMIC_ACQUIRE
#define __NV_ATOMIC_RELEASE __ATOMIC_RELEASE
#define __NV_ATOMIC_ACQ_REL __ATOMIC_ACQ_REL
#define __NV_ATOMIC_SEQ_CST __ATOMIC_SEQ_CST
#define __NV_THREAD_SCOPE_THREAD  __MEMORY_SCOPE_SINGLE
#define __NV_THREAD_SCOPE_BLOCK   __MEMORY_SCOPE_WRKGRP
#define __NV_THREAD_SCOPE_CLUSTER __MEMORY_SCOPE_DEVICE
#define __NV_THREAD_SCOPE_DEVICE  __MEMORY_SCOPE_DEVICE
#define __NV_THREAD_SCOPE_SYSTEM  __MEMORY_SCOPE_SYSTEM
#define __jk_nv_scope(...) __jk_nv_scope_(__VA_ARGS__ __VA_OPT__(,) __MEMORY_SCOPE_SYSTEM)
#define __jk_nv_scope_(s, ...) s
/* the scope argument is optional (system by default) */
#define __nv_atomic_load_n(p, o, ...)          __scoped_atomic_load_n(p, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_load(p, r, o, ...)         __scoped_atomic_load(p, r, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_store_n(p, v, o, ...)      __scoped_atomic_store_n(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_store(p, v, o, ...)        __scoped_atomic_store(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_exchange_n(p, v, o, ...)   __scoped_atomic_exchange_n(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_exchange(p, v, r, o, ...)  __scoped_atomic_exchange(p, v, r, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_compare_exchange_n(p, e, d, w, so, fo, ...) \
    __scoped_atomic_compare_exchange_n(p, e, d, w, so, fo, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_compare_exchange(p, e, d, w, so, fo, ...) \
    __scoped_atomic_compare_exchange(p, e, d, w, so, fo, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_fetch_add(p, v, o, ...)    __scoped_atomic_fetch_add(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_fetch_sub(p, v, o, ...)    __scoped_atomic_fetch_sub(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_fetch_and(p, v, o, ...)    __scoped_atomic_fetch_and(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_fetch_or(p, v, o, ...)     __scoped_atomic_fetch_or(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_fetch_xor(p, v, o, ...)    __scoped_atomic_fetch_xor(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_fetch_min(p, v, o, ...)    __scoped_atomic_fetch_min(p, v, o, __jk_nv_scope(__VA_ARGS__))
#define __nv_atomic_fetch_max(p, v, o, ...)    __scoped_atomic_fetch_max(p, v, o, __jk_nv_scope(__VA_ARGS__))
#endif
