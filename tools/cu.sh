#!/bin/bash
# cu.sh [clang options] -c IN.cu -o OUT.o: one CUDA file to a Mac object, with GPU code for every target in
# CUDA_ARCHS (machine code through tools/ptx2cubin.sh when JACKET_LXRUN and JACKET_ROOT are set) plus the PTX of the
# first, packed by tools/pack-images.py; the forwarder hands NVIDIA's runtime the one for the card.
# CUDA_PATH: the toolkit folder. Uses the SDK's clang/ shims. Logs next to OUT.
set -euo pipefail
H=$(cd "$(dirname "$0")" && pwd); X=$(dirname "$H")/clang
CXX=${LLVM:-/opt/homebrew/opt/llvm/bin}/clang++; CP=${CUDA_PATH:-/nonexistent}; [ -d "$CP/include" ] && mkdir -p "$CP/bin"
ARCHS=${CUDA_ARCHS:-sm_80 sm_86 sm_89 sm_90 sm_100a sm_120a}
args=(); in=""; out=""
while [ $# -gt 0 ]; do case $1 in -c) in=$2; shift 2;; -o) out=$2; shift 2;; *) args+=("$1"); shift;; esac; done
[ -n "$in" ] && [ -n "$out" ] || { echo "usage: cu.sh [clang options] -c IN.cu -o OUT.o" >&2; exit 2; }
AOT=""; [ -n "${JACKET_LXRUN:-}" ] && [ -n "${JACKET_ROOT:-}" ] && AOT="$H/ptx2cubin.sh"
b=${out%.o}; tk=(); [ -d "$CP/include" ] && tk=(--cuda-path=$CP -I$CP/include/cccl)   # no toolkit: the program declares what it uses
# -target-sdk-version: clang picks the launch API from it (else from the macOS SDK's version: the old API)
common=(-fno-caret-diagnostics -Wno-unknown-cuda-version -x cuda -Xclang -target-sdk-version=12.8 ${tk[@]+"${tk[@]}"} -I$X ${args[@]+"${args[@]}"})
imgs=(); first=1
[ -n "${CU_HOST_ONLY:-}" ] && ARCHS_GPU="" || ARCHS_GPU=$ARCHS   # CU_HOST_ONLY: the GPU code (OUT minus .o, .gpu) is there
for a in $ARCHS_GPU; do
  "$CXX" "${common[@]}" --cuda-gpu-arch=$a --cuda-device-only -include "$X/dev_shim.h" -fgpu-approx-transcendentals \
    -S "$in" -o "$b.$a.ptx" 2> "$b.$a.dev.log" || { echo "device ($a): $in" >&2; grep -m3 error "$b.$a.dev.log" >&2; exit 1; }
  if [ $first = 1 ]; then imgs+=("$a:ptx:$b.$a.ptx"); first=0; fi
  if [ -n "$AOT" ]; then
    bash "$AOT" -arch=$a -O3 "$b.$a.ptx" "$b.$a.cubin" 2> "$b.$a.aot.log" || { echo "machine code ($a): $in" >&2; tail -3 "$b.$a.aot.log" >&2; exit 1; }
    imgs+=("$a:cubin:$b.$a.cubin")
  fi
done
[ -z "${CU_HOST_ONLY:-}" ] && python3 "$H/pack-images.py" "$b.gpu" "${imgs[@]}"
"$CXX" "${common[@]}" --cuda-gpu-arch=${ARCHS%% *} --cuda-host-only -UNDEBUG -include "$X/mac_shim.h" \
  -Xclang -fcuda-include-gpubinary -Xclang "$b.gpu" -c "$in" -o "$out" 2> "$b.host.log" || { echo "host: $in" >&2; grep -m3 error "$b.host.log" >&2; exit 1; }
