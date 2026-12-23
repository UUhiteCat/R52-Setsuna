#include <stdint.h>
#include <stddef.h>
typedef struct {uint32_t sizekind,resolution_key,rate_key,quality_key;} OgSizeRow;
typedef struct {uint32_t decoded_ok,raw_size,native_rate,nominal_rate;} OgSizeFacts;
int og_format_decode_native_sizekind(uint32_t,OgSizeFacts *);
int og_format_size_permitted(const OgSizeFacts *);
uint32_t ogboot_rates_applied(void);
int ogboot_enable_admit(uint32_t mode);

int ogboot_low_rate_ready(void);
uint32_t ogboot_rate_fallback_target(void);
int ogboot_rate_observed(uint32_t);
