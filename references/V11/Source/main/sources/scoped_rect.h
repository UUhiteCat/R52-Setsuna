#ifndef OG_SCOPED_RECT_H
#define OG_SCOPED_RECT_H
#include <stdint.h>
#include <stddef.h>

/* Offline ABI v1. These are value snapshots, never pointers to live CC data.
 * same_request_stable must come from a future, proven synchronous ownership
 * boundary. Equal record pointers/indices alone do not establish freshness. */
typedef struct { uint32_t canvas_w,canvas_h,image_x,image_y,image_w,image_h; } OgRect6;
typedef struct { uint64_t record; uint32_t read_index,cap; } OgCcSnapshot;
typedef struct {
 uint32_t magic,version,owned_enabled,consumer_ready;
 uint32_t source_ready,same_request_stable,consumer_kind,device;
 uint32_t key,source_w,source_h,reserved;
 OgCcSnapshot before,after,source_request;
} OgRectContext;

enum { OG_RECT_MAGIC=0x5236474fu, OG_RECT_VERSION=1u,
       OG_RECT_PRIMARY_TFT=1u, OG_RECT_EVF=2u };
enum OgRectResult {
 OG_RECT_APPLIED=1, OG_RECT_BAD_ARGUMENT=2, OG_RECT_BAD_CONTEXT=3,
 OG_RECT_DISABLED=4, OG_RECT_NOT_READY=5, OG_RECT_REQUEST_UNSTABLE=6,
 OG_RECT_CAP=7, OG_RECT_DISPLAY=8, OG_RECT_SOURCE=9, OG_RECT_NATIVE_MISMATCH=10
};

/* Defaults intentionally cannot enable the feature. No hardware/global reads.
 * The caller must own a valid, writable local span: 24 bytes for TFT, 72 bytes for EVF (A,C,B) and must supply an
 * immutable context valid for this call. Only this rect may be written. */
extern const OgRectContext og_rect_default_context;
uint32_t og_rect_prepare(OgRect6 *owned_local,const OgRectContext *context);

/* Internal callable ABI adapter only, NOT a native callsite hook. x0/x1 are
 * prepare's inputs; all GPRs, SP and NZCV are preserved, including x0. SIMD is
 * untouched because every compiled module function uses general registers. */
void og_rect_guard_preserving(OgRect6 *owned_local,const OgRectContext *context);

_Static_assert(sizeof(OgRect6)==24,"rect ABI");
_Static_assert(sizeof(OgCcSnapshot)==16,"snapshot ABI");
_Static_assert(sizeof(OgRectContext)==96,"context ABI");
_Static_assert(offsetof(OgRectContext,before)==48,"before ABI");
_Static_assert(offsetof(OgRectContext,after)==64,"after ABI");
_Static_assert(offsetof(OgRectContext,source_request)==80,"source ABI");
#endif
