#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "../native/fieldkit_progress_bridge.c"
static vise_tick_fn tick_fn; static vise_event_fn event_fn,vehicle_fn;
static unsigned scans,emits; static int valid_target=1,alive=1,header_type=0;
static uint64_t raw[5+2*64]={0};
static char last[2600];
static void VISE_CALL logger(void *ctx,vise_log_level_t level,vise_str_view_t msg) { (void)ctx;(void)level;(void)msg; }
static vise_status_t VISE_CALL target(void *ctx,vise_target_image_info_v1 *out) { (void)ctx;out->base_address=1;out->build=sv(valid_target?"1.0.2.1":"9.9.9.9");return VISE_OK; }
static vise_status_t VISE_CALL invoke_mock(void *ctx,uint64_t hash,vise_native_ctx_v1 *c) {
    (void)ctx;assert(c->size==sizeof *c);
    if(hash==FADED_IN) { c->return_count=1;c->returns[0]=alive; }
    else if(hash==PLAYER_PED) { c->return_count=2;c->returns[0]=1;c->returns[1]=2; }
    else if(hash==NEARBY_PEDS || hash==NEARBY_VEHICLES) {
        assert(c->arg_count==(hash==NEARBY_PEDS?4:3) && c->args[0]==1 && c->args[1]==2); if(hash==NEARBY_PEDS) assert(c->args[3]==UINT64_MAX);
        ++scans;memset(raw,0,sizeof raw);
        if(header_type==0) { raw[1]=(UINT64_C(32)<<32)|2;raw[2]=16; }
        else if(header_type==1) raw[2]=2;
        else raw[2]=100000;
        raw[5]=1;raw[6]=2;raw[7]=0x1122;raw[8]=0x3344;
        *(uint64_t*)(uintptr_t)c->args[2]=(uint64_t)(uintptr_t)raw;
    }
    else assert(0);
    return VISE_OK;
}
static vise_status_t VISE_CALL tickreg(void *ctx,vise_tick_fn fn,void *u,vise_handle_t *out) {(void)ctx;(void)u;tick_fn=fn;*out=(vise_handle_t){1,1};return VISE_OK;}
static vise_status_t VISE_CALL tickunreg(void *ctx,vise_handle_t id) {(void)ctx;(void)id;tick_fn=0;return VISE_OK;}
static vise_status_t VISE_CALL sub(void *ctx,vise_str_view_t n,vise_event_fn fn,void *u,vise_handle_t *out) {(void)ctx;(void)u;if(n.len==strlen("fieldkit.progress.scan") && !memcmp(n.data,"fieldkit.progress.scan",n.len)){event_fn=fn;*out=(vise_handle_t){2,1};}else{vehicle_fn=fn;*out=(vise_handle_t){3,1};}return VISE_OK;}
static vise_status_t VISE_CALL unsub(void *ctx,vise_handle_t h) {(void)ctx;if(h.id==2)event_fn=0;else vehicle_fn=0;return VISE_OK;}
static vise_status_t VISE_CALL emit_mock(void *ctx,vise_str_view_t n,vise_str_view_t payload,uint32_t flags) {
    (void)ctx;assert(n.len==strlen("fieldkit.progress.peds") || n.len==strlen("fieldkit.response.vehicles"));assert(flags==VISE_EVENT_EMIT_DEFERRED);assert(payload.len<sizeof last);
    memcpy(last,payload.data,payload.len);last[payload.len]=0;++emits;return VISE_OK;
}
static void request(void) { event_fn(0,sv("fieldkit.progress.scan"),(vise_str_view_t){0});tick_fn(0,0.1); }
int main(void) {
    vise_host_api_v1 host={0};host.size=sizeof host;host.abi_major=1;host.abi_minor=9;
    host.log=logger;host.target_image=target;host.invoke_native=invoke_mock;host.register_tick=tickreg;host.unregister_tick=tickunreg;
    host.subscribe_event=sub;host.unsubscribe_event=unsub;host.emit_event=emit_mock;
    vise_plugin_info_v1 info={0};assert(vise_plugin_init(&host,&info)==VISE_OK);
    tick_fn(0,0.1);assert(scans==0);
    request();assert(scans==1 && emits==1 && strstr(last,"22110000000000004433000000000000"));
    assert(strstr(last,"\"peds\":[\"22110000000000004433000000000000\"]"));
    header_type=1;request();assert(emits==2);
    header_type=2;request();assert(emits==2);
    valid_target=0;request();assert(scans==3);
    valid_target=1;alive=0;request();assert(scans==3);
    alive=1;header_type=0;vehicle_fn(0,sv("fieldkit.response.scan"),(vise_str_view_t){0});tick_fn(0,0.1);assert(scans==4 && emits==3 && strstr(last,"\"vehicles\":"))
    ;vise_plugin_shutdown(&host);assert(tick_fn==0 && event_fn==0 && vehicle_fn==0);
    puts("PASS native progression bridge: target guard, managed array bounds, handle encoding, request lifecycle");return 0;
}
