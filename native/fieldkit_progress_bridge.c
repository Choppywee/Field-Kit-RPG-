// FieldKit 0.8: read-only nearby pedestrian enumeration via VISE's native ABI.
// The game allocates a managed array; copy the returned handles during this tick,
// never retain or modify game memory. No detours, offsets into the game image,
// pool walks, or native mutations. Managed array format: VISE / Kerosene MIT
// research (see docs/THIRD_PARTY.md).
#include "vise.h"
#include <stdio.h>
#include <stdatomic.h>
#include <string.h>
#include <stdint.h>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
static int safe_read(uintptr_t p,void *out,size_t n) {
    if(p<0x10000 || p+n<p || !n) return 0;
    SIZE_T read=0;
    return ReadProcessMemory(GetCurrentProcess(),(void*)p,out,n,&read)!=0 && read==n;
}
#else
// Only the offline mock target supplies valid local arrays.
static int safe_read(uintptr_t p,void *out,size_t n) {
    if(p<0x10000 || p+n<p || !n) return 0;
    memcpy(out,(void*)p,n); return 1;
}
#endif
#define PLAYER_PED UINT64_C(0x6471F11FF69D8A77)
#define NEARBY_PEDS UINT64_C(0x8173B594DC070A03)
#define NEARBY_VEHICLES UINT64_C(0x05DEF27D30079634)
#define FADED_IN UINT64_C(0x0430B50DC8065BD9)
static const vise_host_api_v1 *api;
static vise_handle_t tick_id,sub_id,vehicle_sub_id;
static atomic_bool requested,vehicles_requested;
static int warned;
typedef struct { uint64_t lo,hi; } game_handle;
static vise_str_view_t sv(const char *s) { return (vise_str_view_t){s,strlen(s)}; }
static int invoke(uint64_t hash,vise_native_ctx_v1 *ctx) {
    ctx->size=sizeof(*ctx);
    return api->invoke_native(api->ctx,hash,ctx)==VISE_OK;
}
static int matched_target(void) {
    vise_target_image_info_v1 img={0}; img.size=sizeof img;
    if(api->target_image(api->ctx,&img)!=VISE_OK || !img.base_address) return 0;
    return img.build.len==7 && img.build.data && memcmp(img.build.data,"1.0.2.1",7)==0;
}
static void hex_handle(game_handle h,char out[33]) {
    const unsigned char *b=(const unsigned char*)&h;
    static const char hex[]="0123456789ABCDEF";
    for(unsigned i=0;i<16;i++) { out[2*i]=hex[b[i]>>4]; out[2*i+1]=hex[b[i]&15]; }
    out[32]=0;
}
// Current profile has at most 32 local ped handles. Accommodate both the
// documented count/capacity header and the trainer's count field; reject
// implausible arrays instead of walking arbitrary addresses.
static int read_handles(uintptr_t ptr,game_handle out[64],size_t *count) {
    uint64_t q[5]={0};
    *count=0;
    if(!safe_read(ptr,q,sizeof q)) return 0;
    uint64_t n;
    uint32_t cap=(uint32_t)(q[1]>>32), num=(uint32_t)q[1];
    if(cap>0 && cap<=64 && q[2]==16 && num<=cap) n=num;
    else if(q[2]<=64) n=q[2];
    else return 0;
    if(n==0) return 1;
    if(!safe_read(ptr+0x28u,out,(size_t)n*sizeof(game_handle))) return 0;
    *count=(size_t)n; return 1;
}
static void VISE_CALL on_request(void *user,vise_str_view_t name,vise_str_view_t payload) {
    (void)user;(void)name;(void)payload; atomic_store(&requested,1);
}
static void VISE_CALL on_vehicle_request(void *user,vise_str_view_t name,vise_str_view_t payload) {
    (void)user;(void)name;(void)payload; atomic_store(&vehicles_requested,1);
}
static void scan_and_emit(game_handle ped,uint64_t hash,const char *key,const char *event) {
    _Alignas(16) uint64_t buffer[8]={0};
    vise_native_ctx_v1 c={0}; c.arg_count=hash==NEARBY_PEDS?4:3;
    c.args[0]=ped.lo; c.args[1]=ped.hi; c.args[2]=(uint64_t)(uintptr_t)buffer; c.args[3]=UINT64_MAX;
    if(!invoke(hash,&c)) return;
    game_handle peds[64]; size_t count;
    if(!read_handles((uintptr_t)buffer[0],peds,&count)) return;
    char json[2600],h[33]; hex_handle(ped,h);
    size_t pos=(size_t)snprintf(json,sizeof json,"{\"player\":\"%s\",\"%s\":[",h,key);
    int emitted=0;
    for(size_t i=0;i<count;i++) {
        if(!(peds[i].lo||peds[i].hi) || (peds[i].lo==ped.lo && peds[i].hi==ped.hi)) continue;
        hex_handle(peds[i],h);
        int n=snprintf(json+pos,sizeof json-pos,"%s\"%s\"",emitted?",":"",h);
        if(n<0 || (size_t)n>=sizeof json-pos) return;
        pos+=(size_t)n; emitted=1;
    }
    if(pos+3>sizeof json) return;
    json[pos++]=']'; json[pos++]='}';json[pos]=0;
    api->emit_event(api->ctx,sv(event),(vise_str_view_t){json,pos},VISE_EVENT_EMIT_DEFERRED);
}
static void VISE_CALL on_tick(void *user,double dt) {
    (void)user;(void)dt;
    int peds=atomic_exchange(&requested,0), vehicles=atomic_exchange(&vehicles_requested,0);
    if(!api || (!peds&&!vehicles)) return;
    if(!matched_target()) {
        if(!warned) { warned=1; api->log(api->ctx,VISE_LOG_WARN,sv("FieldKit progression: target profile unavailable; combat XP paused")); }
        return;
    }
    vise_native_ctx_v1 c={0};
    if(!invoke(FADED_IN,&c) || c.return_count<1 || !c.returns[0]) return;
    c=(vise_native_ctx_v1){0};
    if(!invoke(PLAYER_PED,&c) || c.return_count<2 || !(c.returns[0]||c.returns[1])) return;
    game_handle ped={c.returns[0],c.returns[1]};
    if(peds) scan_and_emit(ped,NEARBY_PEDS,"peds","fieldkit.progress.peds");
    if(vehicles) scan_and_emit(ped,NEARBY_VEHICLES,"vehicles","fieldkit.response.vehicles");
}
static void release(void) {
    if(!api) return;
    if(vise_handle_valid(tick_id)) api->unregister_tick(api->ctx,tick_id);
    if(vise_handle_valid(sub_id)) api->unsubscribe_event(api->ctx,sub_id);
    if(vise_handle_valid(vehicle_sub_id)) api->unsubscribe_event(api->ctx,vehicle_sub_id);
    tick_id=sub_id=vehicle_sub_id=(vise_handle_t){0}; api=0;
}
VISE_PLUGIN_ENTRY(const vise_host_api_v1 *host,vise_plugin_info_v1 *info) {
    if(!host || !info || host->abi_major!=1 || host->abi_minor<3 ||
       host->size<offsetof(vise_host_api_v1,emit_event)+sizeof(host->emit_event)) return VISE_ERR_ABI_MISMATCH;
    if(!host->target_image || !host->invoke_native || !host->subscribe_event || !host->unsubscribe_event ||
       !host->register_tick || !host->unregister_tick || !host->emit_event || !host->log) return VISE_ERR_NOT_SUPPORTED;
    if(api) return VISE_ERR_ALREADY_REGISTERED;
    api=host; warned=0; atomic_store(&requested,0); atomic_store(&vehicles_requested,0);
    if(api->subscribe_event(api->ctx,sv("fieldkit.progress.scan"),on_request,0,&sub_id)!=VISE_OK ||
       api->subscribe_event(api->ctx,sv("fieldkit.response.scan"),on_vehicle_request,0,&vehicle_sub_id)!=VISE_OK ||
       api->register_tick(api->ctx,on_tick,0,&tick_id)!=VISE_OK) { release(); return VISE_ERR_UNAVAILABLE; }
    *info=(vise_plugin_info_v1){sizeof(*info),1,3,sv("FieldKit Progression"),sv("0.9.6"),sv("FieldKit")};
    api->log(api->ctx,VISE_LOG_INFO,sv("FieldKit progression bridge loaded"));
    return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1 *host) { if(host==api) release(); }
