#!/bin/bash
# llama.cpp.sh: llama.cpp's CUDA backend for the Mac, built by clang alone: each .cu to PTX (sm_120) and a Mac
# object with that PTX embedded; one forwarding library (Jacket SDK) for every CUDA name the objects import.
#   llama.cpp.sh LLAMA_SRC BUILD_DIR    (CUDA_PATH: the toolkit folder, NVIDIA's headers and libdevice)
# BUILD_DIR: a llama.cpp build made with -DBUILD_SHARED_LIBS=ON -DGGML_BACKEND_DL=ON -DGGML_METAL=OFF; this adds
# bin/libggml-cuda.so, which ggml loads by itself, and libjacket-cuda.dylib, the forwarder it uses.
set -euo pipefail
H=$(cd "$(dirname "$0")" && pwd); SDK=$(dirname "$H"); SRC=$1; B=$2; X=$SDK/clang
CP=${CUDA_PATH:?CUDA_PATH: the toolkit folder}; mkdir -p "$CP/bin"; CXX=${LLVM:-/opt/homebrew/opt/llvm/bin}/clang++
O=$B/cuda-obj; mkdir -p "$O"
D=$SRC/ggml/src/ggml-cuda
srcs=$(ls $D/*.cu $D/template-instances/mmq*.cu $D/template-instances/mmf*.cu $D/template-instances/fattn-vec-instance-f16-f16.cu \
  $D/template-instances/fattn-tile-instance-f16-f16-*.cu $D/template-instances/fattn-mma-f16-instance-f16-f16-*.cu)
FA=""; for k in q4_0 q4_1 q5_0 q5_1 q8_0 bf16 f16 f8_e4m3; do for v in q4_0 q4_1 q5_0 q5_1 q8_0 bf16 f16 f8_e4m3; do
  K=$(echo $k | tr a-z A-Z); V=$(echo $v | tr a-z A-Z); FA="$FA -DGGML_CUDA_FA_${K}_${V}=$([ $k-$v = f16-f16 ] && echo 1 || echo 0)"; done; done
export CXX CP O SRC FA X
one() {
  f=$1; n=$(basename "$f" .cu); x=""; case $n in fattn|fattn-tile) x="$FA";; ggml-cuda) x='-DGGML_CUDA_FA_QUANTS="f16-f16"';; esac
  common=(-fno-caret-diagnostics -Wno-unknown-cuda-version -x cuda --cuda-path=$CP -I$CP/include/cccl -I$X
    --cuda-gpu-arch=sm_120 -O3 -std=c++17 -fPIC -DNDEBUG -DGGML_BACKEND_DL -DGGML_BACKEND_BUILD -DGGML_BACKEND_SHARED
    -DGGML_SHARED -DGGML_CUDA_USE_GRAPHS=0 -I$SRC/ggml/include -I$SRC/ggml/src -I$SRC/ggml/src/ggml-cuda $x)
  "$CXX" "${common[@]}" --cuda-device-only -include $X/dev_shim.h -fgpu-approx-transcendentals -S "$f" -o "$O/$n.ptx" 2> "$O/$n.dev.log" || { echo "device: $n"; grep -m3 error "$O/$n.dev.log"; return 1; }
  "$CXX" "${common[@]}" --cuda-host-only -UNDEBUG -include $X/mac_shim.h -Xclang -target-sdk-version=12.8 \
    -Xclang -fcuda-include-gpubinary -Xclang "$O/$n.ptx" -c "$f" -o "$O/$n.o" 2> "$O/$n.host.log" || { echo "host: $n"; grep -m3 error "$O/$n.host.log"; return 1; }
}
export -f one
[ "${ONLY:-}" ] && srcs=$(echo "$srcs" | grep -E "$ONLY")
[ "${LINK_ONLY:-}" ] || echo "$srcs" | xargs -P ${JOBS:-10} -I{} bash -c 'one "$@"' _ {}
# one forwarder for the runtime, cuBLAS and the driver API: one lxrun serves them all
[ "${COMPILE_ONLY:-}" ] && exit 0
bash "$SDK/forward/link.sh" "$B/libjacket-cuda.dylib" '^(_*cuda|cublas|cu[A-Z])' \
  "libcudart.so.13:libcublas.so.13:libcublasLt.so.13:libcuda.so.1" $O/*.o
"$CXX" -dynamiclib -o "$B/bin/libggml-cuda.so" $O/*.o -L"$B/bin" -lggml-base -L"$B" -ljacket-cuda \
  -Wl,-rpath,@loader_path -Wl,-rpath,"$B"
echo "built $B/bin/libggml-cuda.so"
