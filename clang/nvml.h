/* nvml.h: the few NVML declarations ggml names, written by hand from NVIDIA's public NVML API reference
   (docs.nvidia.com/deploy/nvml-api). ggml looks the functions up at run time; on the Mac the library isn't
   there, so they are never called. Not NVIDIA's header. */
#pragma once
#ifdef __cplusplus
extern "C" {
#endif
typedef enum nvmlReturn_enum { NVML_SUCCESS = 0 } nvmlReturn_t;
typedef struct nvmlDevice_st *nvmlDevice_t;
typedef enum nvmlBrandType_enum {
    NVML_BRAND_UNKNOWN = 0, NVML_BRAND_QUADRO = 1, NVML_BRAND_QUADRO_RTX = 12, NVML_BRAND_NVIDIA_RTX = 13
} nvmlBrandType_t;
nvmlReturn_t nvmlInit_v2(void);
nvmlReturn_t nvmlShutdown(void);
nvmlReturn_t nvmlDeviceGetHandleByPciBusId_v2(const char *pciBusId, nvmlDevice_t *device);
nvmlReturn_t nvmlDeviceGetBrand(nvmlDevice_t device, nvmlBrandType_t *type);
#ifdef __cplusplus
}
#endif
