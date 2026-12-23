#ifndef DGO_RC1_H
#define DGO_RC1_H
#include <stdint.h>
enum { APS_W=5376, APS_H=3574, APS_PITCH=APS_W*14/8, APS_FRAME=APS_H*APS_PITCH,
       APS_TOP=172, APS_BOTTOM=APS_TOP+3392, APS_LEFT=272, APS_RIGHT=APS_LEFT+5088 };
enum { DGO_W=8480,DGO_H=5650,DGO_PITCH=14840,DGO_ROWS=16,DGO_BAND=DGO_PITCH*DGO_ROWS,
       DGO_FRAME=DGO_PITCH*DGO_H,DGO_LEVELS=16384,DGO_TABLE=28*4*DGO_LEVELS*4,
       DGO_ALLOC=DGO_TABLE+2*DGO_BAND+63 };
typedef struct {
    uint32_t ready,reason,attempts,completed;
    uint32_t rows,elapsed_ms,read_dma,write_dma;
    int32_t target_sv,low_sv;
    uint32_t table_index,table_hash,heap_bytes,fallbacks,selected_hi,received;
} FusionState;
_Static_assert(sizeof(FusionState)==64,"RC1 receipt");
typedef struct {
    uint64_t hz,read_h,read_l,write_h,map,copy,finish,scalar,neon,margins,mask,wall,slowest;
    uint32_t scalar_rows,neon_rows;
} FusionTiming;
_Static_assert(sizeof(FusionTiming)==112,"RC1 clock counters");
void neon_row(uint8_t *,const uint8_t *,const uint32_t *,uint32_t);
int fusion_index(int32_t,int32_t);
void fusion_boot(volatile FusionState *);
int fusion_receive(uint64_t,uint64_t,uint64_t,volatile FusionState *,volatile uint32_t *,volatile uint32_t *,volatile FusionTiming *,unsigned);
void fusion_band(uint8_t *,const uint8_t *,uint32_t,uint32_t,const uint32_t *);
#endif
