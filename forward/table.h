/* table.h: a program's (or library's) forwarded names, linked into it (stubgen.sh). Its stubs pass their index and
   this table to libjacket-forward.dylib, the one forwarder core per process, which starts lxrun once and loads each
   table's Linux libraries the first time one of its functions is called. */
#ifndef JACKET_TABLE_H
#define JACKET_TABLE_H
#include <stdint.h>
struct jk_table {
    const char *const *names;   /* the imported names, by stub index */
    int n;
    const char *libs;           /* NVIDIA's Linux libraries they come from, separated by ':' */
    uint64_t *fns;              /* n entries, filled in on first call: the Linux functions' addresses */
    int reg;                    /* the index of __cudaRegisterFatBinary, or -1; -2 until looked up */
    int loaded;                 /* libs loaded in lxrun */
};
#endif
