#!/usr/bin/env python3
"""pack-images.py OUT IMAGE...: several GPU images in one (forward/images.h). IMAGE: ARCH:KIND:FILE, ARCH like
sm_86 or sm_120a (an "a" makes a cubin exact-only), KIND cubin or ptx. PTX gets a terminating zero."""
import struct, sys, zlib
out, specs = sys.argv[1], sys.argv[2:]
items = []
for s in specs:
    arch, kind, path = s.split(":", 2)
    a = arch.removeprefix("sm_").removeprefix("compute_")
    exact = a.endswith("a"); a = a.rstrip("af")
    data = open(path, "rb").read()
    if kind == "ptx": data += b"\0"
    items.append((int(a), 2 if kind == "ptx" else (1 if exact else 0), zlib.compress(data, 6), len(data)))
head = 16 + 32 * len(items)
off, body, table = head, b"", b""
for arch, kind, data, usize in items:
    pad = (-off) % 16; body += b"\0" * pad; off += pad
    table += struct.pack("<IIQQQ", arch, kind, off, len(data), usize); body += data; off += len(data)
open(out, "wb").write(b"JKIMAGES" + struct.pack("<II", len(items), 0) + table + body)
