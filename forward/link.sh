#!/bin/bash
# link.sh: a forwarding Mac library for a program, from the names the program imports.
#   link.sh LIBRARY PATTERN "LINUX_LIBS" FILE...
# e.g. link.sh out/libcuda.dylib '^cu' libcuda.so.1 out/driver_add.o
# LIBRARY gets one stub per name in FILE's imports that matches PATTERN; each forwards its call, registers as they
# are, to the function of that name in LINUX_LIBS (NVIDIA's Linux libraries, loaded by Jacket on the user's Mac).
set -euo pipefail
H=$(cd "$(dirname "$0")" && pwd)
lib=$1; pat=$2; libs=$3; shift 3
gen="$(dirname "$lib")/$(basename "$lib" .dylib)-stubs"; mkdir -p "$(dirname "$lib")"
bash "$H/stubgen.sh" "$gen" "$pat" "$@"
sed -n 's/^\(_.*\):$/\1/p' "$gen.S" > "$gen.exports"
cc -O2 -c "$gen.S" -o "$gen.o"; cc -O2 -c "$gen-names.c" -o "$gen-names.o"
cc -c "$H/fwd.S" -o "$gen-common.o"
cc -g -O2 -Wall -fvisibility=hidden -I"$H" -DLX_DEFAULT_LIBS="\"$libs\"" -c "$H/fwd.c" -o "$gen-fwd.o"
cc -dynamiclib -o "$lib.new" "$gen.o" "$gen-names.o" "$gen-fwd.o" "$gen-common.o" \
  -lz -Wl,-exported_symbols_list,"$gen.exports" -install_name "@rpath/$(basename "$lib")"
codesign -s - -f "$lib.new" 2>/dev/null; mv "$lib.new" "$lib"
echo "built $lib (loads $libs)"
