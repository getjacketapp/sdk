# Jacket SDK: build the examples with LLVM's clang alone (no NVIDIA headers or tools), each linked against
# forwarding libraries made from its own imports (forward/). Running them needs Jacket and an NVIDIA eGPU.
#   make                 everything into out/
#   make LLVM=/path/bin  another LLVM (the .cu example needs clang with CUDA support; Apple's clang has none)
LLVM ?= /opt/homebrew/opt/llvm/bin
OUT  ?= out
# .cu: device code to PTX (sm_120: Blackwell; the driver compiles PTX for newer cards too), then the host code with
# that PTX embedded. -target-sdk-version picks clang's CUDA 9.2+ launch hooks without a CUDA installation.
CUFLAGS = -x cuda -nocudainc -nocudalib -Xclang -target-sdk-version=12.8 -O2 -Iinclude -Iexamples

.PHONY: all clean
all: $(OUT)/driver_add $(OUT)/call_cost $(OUT)/runtime_add

$(OUT)/%.o: examples/%.c include/cudadrv.h
	@mkdir -p $(OUT)
	clang -O2 -Wall -Iinclude -c $< -o $@

# one forwarding libcuda for both Driver API examples: the names they import
$(OUT)/libcuda.dylib: $(OUT)/driver_add.o $(OUT)/call_cost.o forward/* Makefile
	bash forward/link.sh $@ '^cu' libcuda.so.1 $(OUT)/driver_add.o $(OUT)/call_cost.o

$(OUT)/driver_add $(OUT)/call_cost: $(OUT)/%: $(OUT)/%.o $(OUT)/libcuda.dylib
	clang $< -o $@ -L$(OUT) -lcuda -Wl,-rpath,@executable_path

$(OUT)/runtime_add.o: examples/runtime_add.cu examples/cuda_test.h include/cudart.h
	@mkdir -p $(OUT)
	"$(LLVM)/clang++" $(CUFLAGS) --cuda-device-only --cuda-gpu-arch=sm_120 -S $< -o $(OUT)/runtime_add.ptx
	"$(LLVM)/clang++" $(CUFLAGS) --cuda-host-only -Xclang -fcuda-include-gpubinary -Xclang $(OUT)/runtime_add.ptx -c $< -o $@

# the Runtime API and the compiler's hooks (__cudaRegisterFatBinary, ...) both come from NVIDIA's libcudart
$(OUT)/libcudart.dylib: $(OUT)/runtime_add.o forward/* Makefile
	bash forward/link.sh $@ '^_*cuda' libcudart.so.13 $(OUT)/runtime_add.o

$(OUT)/runtime_add: $(OUT)/runtime_add.o $(OUT)/libcudart.dylib
	"$(LLVM)/clang++" $< -o $@ -L$(OUT) -lcudart -Wl,-rpath,@executable_path

clean:
	rm -rf $(OUT)
