/* Publisher constants only; this component contains no publisher. */
#define SAMPLER_NATIVE_PAGE 0xe0c60000ull
#define SAMPLER_SHADOW_PAGE 0x7cf000ull
#define SAMPLER_L3_LEAF 0x7c5300ull
#define SAMPLER_NATIVE_PAGE_HASH 0xbf2726ccu
#define SAMPLER_CODE_PAGE 0x7d7000ull
#define SAMPLER_CODE_BYTES 1164u
#define SAMPLER_DIAGNOSTIC_STATE 0x7d5800ull
#define SAMPLER_DIAGNOSTIC_BYTES 256u
#define SAMPLER_STATE_MAGIC 0x504d4153u
#define SAMPLER_STATE_RECIPE 0x42365202u
#define SAMPLER_CONTRACT_VALID_OFFSET 8u
#define SAMPLER_STAGE_OFFSET 12u
#define SAMPLER_CONTRACT_READY_VALUE 1u
#define SAMPLER_PUBLISHED_STAGE 4u
static const unsigned sampler_original24[6]={0xf0005ec1u,0x910ce026u,0xb9400004u,0xaa0003e5u,0xaa0603e2u,0x52800003u};
static const unsigned sampler_patch24[6]={0xa9bf47f0u,0x58000070u,0xd61f0200u,0xd503201fu,0x7d7000u,0x0u};
static const unsigned sampler_bridge_original8[2]={0xd503201fu,0xd503201fu};
static const unsigned sampler_bridge_patch8[2]={0xa8c147f0u,0x17ffffc8u};
#define SAMPLER_HOOK_OFFSET 0x210u
#define SAMPLER_BRIDGE_OFFSET 0x304u
