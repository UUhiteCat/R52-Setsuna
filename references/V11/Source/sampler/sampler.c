#include "sampler.h"

#define STATE ((volatile SamplerState *)(uintptr_t)SAMPLER_STATE_ADDRESS)

typedef struct {
    uint32_t capture_key;
    uint32_t video_system;
    uint32_t rate_index;
    uint32_t native_cap;
} MovieRate;

static const MovieRate movie_rates[] = {
    {6000, 0, 0, 55},
    {5000, 1, 1, 55},
    {3000, 0, 2, 54},
    {2500, 1, 3, 54},
    {2400, 0, 4, 54},
    {2400, 2, 9, 54}
};

static const uint32_t common_key_tail[7] = {0, 0, 0, 0, 0, 0, 5};

void sampler_after_native(uintptr_t key, uint32_t native_return, uint64_t caller) {
    volatile SamplerState *state = STATE;
    if (state->magic != SAMPLER_MAGIC || state->recipe != SAMPLER_RECIPE ||
        __atomic_load_n(&state->contract_valid, __ATOMIC_ACQUIRE) != 1u) {
        return;
    }

    uint32_t sequence = __atomic_fetch_add(&state->calls, 1u, __ATOMIC_RELAXED) + 1u;
    uint32_t input[10] = {0};
    uint32_t before[3] = {0};
    uint32_t after[3] = {0};
    uint32_t reason = SAMPLER_NATIVE_FAILED;

    if (native_return != 0u) {
        __atomic_fetch_add(&state->native_failed, 1u, __ATOMIC_RELAXED);
    } else {
        volatile uint32_t *words = (volatile uint32_t *)key;
        for (unsigned index = 0; index < 10; ++index) {
            input[index] = words[index];
        }
        for (unsigned index = 0; index < 3; ++index) {
            before[index] = words[index + 10];
            after[index] = before[index];
        }

        unsigned tail_index = 0;
        while (tail_index < 7 && input[tail_index + 3] == common_key_tail[tail_index]) {
            ++tail_index;
        }
        reason = SAMPLER_OTHER_KEY;
        if (tail_index == 7 && (input[2] == 10u || input[2] == 11u)) {
            for (unsigned index = 0; index < sizeof(movie_rates) / sizeof(movie_rates[0]); ++index) {
                const MovieRate *rate = &movie_rates[index];
                if (input[0] != rate->capture_key || input[1] != rate->video_system) {
                    continue;
                }
                reason = SAMPLER_OTHER_OUTPUT;
                if (before[0] == rate->native_cap && before[1] == rate->rate_index && before[2] == 3u) {
                    words[10] = 54u;
                    after[0] = 54u;
                    reason = SAMPLER_ADMITTED;
                    if (before[0] == 55u) {
                        __atomic_fetch_add(&state->mapped_calls, 1u, __ATOMIC_RELAXED);
                    } else {
                        __atomic_fetch_add(&state->native_target_calls, 1u, __ATOMIC_RELAXED);
                    }
                }
                break;
            }
        }
    }

    uint32_t *counter = reason == SAMPLER_ADMITTED ? (uint32_t *)&state->admitted : (uint32_t *)&state->passthrough;
    __atomic_fetch_add(counter, 1u, __ATOMIC_RELAXED);
    uint32_t expected = 0;
    if (__atomic_compare_exchange_n(&state->lock, &expected, 1u, 0, __ATOMIC_ACQUIRE, __ATOMIC_RELAXED)) {
        __atomic_store_n(&state->sequence, 0, __ATOMIC_RELAXED);
        state->key_pointer = key;
        state->caller = caller;
        state->native_return = native_return;
        state->reason = reason;
        for (unsigned index = 0; index < 10; ++index) {
            state->key[index] = input[index];
        }
        for (unsigned index = 0; index < 3; ++index) {
            state->outputs_before[index] = before[index];
            state->outputs_after[index] = after[index];
        }
        __atomic_store_n(&state->sequence, sequence, __ATOMIC_RELEASE);
        __atomic_store_n(&state->lock, 0, __ATOMIC_RELEASE);
    }
}
