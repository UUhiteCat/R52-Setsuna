#include <stdint.h>
#include <stddef.h>
#define SAMPLER_STATE_ADDRESS 0x7d5800u
#define SAMPLER_MAGIC 0x504d4153u
#define SAMPLER_RECIPE 0x42365202u
typedef struct {
    uint32_t magic,recipe,contract_valid,stage;
    uint32_t calls,admitted,passthrough,native_failed;
    uint64_t key_pointer,caller;
    uint32_t native_return,reason,sequence,lock;
    uint32_t key[10],outputs_before[3],outputs_after[3];
    uint32_t mapped_calls, native_target_calls;
    uint32_t reserved[30];
} SamplerState;
_Static_assert(sizeof(SamplerState)==256,"fixed RAM diagnostic reservation");
_Static_assert(offsetof(SamplerState,key)==64,"diagnostic ABI");
enum SamplerReason {SAMPLER_ADMITTED=0,SAMPLER_NATIVE_FAILED=1,
                    SAMPLER_OTHER_KEY=2,SAMPLER_OTHER_OUTPUT=3};
void sampler_after_native(uintptr_t key,uint32_t native_return,uint64_t caller);
