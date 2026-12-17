/* lxcall.h: a call from Mac code into Linux code running in lxrun, shared by lxrun, the Mac
 * forwarder (fwd.c, fwd.S) and the Linux helper (host.c, invoke.S). Both sides are arm64 with the same calling
 * convention, and pointers are the same on both (split.h), so a call is its registers: x0-x8, q0-q7 and the first words of the
 * stack. The result comes back in the same places (x0, x1, q0-q3). Offsets are used by the assembly: keep them. */
#ifndef JACKET_LXCALL_H
#define JACKET_LXCALL_H
#include <stdint.h>

#define LXCALL_STACK 16                 /* stack words passed (arguments past the registers) */
struct lxcall {
    uint64_t fn;                        /*   0: the Linux function */
    uint64_t x[9];                      /*   8: x0-x8 */
    uint64_t q[16];                     /*  80: q0-q7, low then high */
    uint64_t nstack;                    /* 208: stack words to pass (even) */
    uint64_t stack[LXCALL_STACK];       /* 216 */
};
/* a call the other way: NVIDIA's code calling a function of the Mac program (a callback). lxrun fills c with the
   Linux thread's registers and bumps req; the program makes the call and sets done = req, the result in c. */
struct lxcb {
    volatile uint32_t req, done, pad[2];
    struct lxcall c;
};
/* one per Mac thread that calls in, served by one Linux thread */
struct lxslot {
    volatile uint32_t req, resp;        /* the caller bumps req; the server sets resp = req when the call is done */
    volatile uint32_t started, bell;    /* bell: bumped (and woken) when resp or cb.req changes; the caller waits on it */
    struct lxcall c;
    struct lxcb cb;                     /* a callback made while this slot's call runs: the caller's thread makes it */
};
/* what the helper hands lxrun when it is ready */
struct lxready {
    uint64_t dlopen, dlsym, dlerror;    /* the helper's libc functions, called like any other */
    uint64_t new_worker;                /* struct lxslot *new_worker(void): a new slot, with a Linux thread serving it */
};
#define LXSYS_READY 0x4c5800            /* x0: struct lxready *; returns the first slot (served by the main thread) */
#define LXSYS_SERVE 0x4c5801            /* x0: struct lxslot *; finishes the last call, returns the next one's lxcall */
#endif
