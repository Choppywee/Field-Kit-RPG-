// Build from release root: cc -std=c11 -I native/include tests/native_pause_test.c -o /tmp/fieldkit-pause-test
#include <assert.h>
#include <stdio.h>
#include "../native/fieldkit_pause.c"
static vise_pause_entry_desc_v1 desc;
static unsigned events,returns,activations,unregs,draws;
static vise_hud_fn draw_callback;
static uint32_t next_id=10;
static vise_status_t VISE_CALL regtick(void *c,vise_tick_fn f,void *u,vise_handle_t *h) { (void)c;(void)f;(void)u; *h=(vise_handle_t){next_id++,1};return VISE_OK; }
static vise_status_t VISE_CALL reghud(void*c,vise_hud_fn f,void*u,vise_handle_t*h){(void)c;(void)u;draw_callback=f;*h=(vise_handle_t){next_id++,1};return VISE_OK;}
static void VISE_CALL drawrect(void*c,float x,float y,float w,float h,float r,float g,float b,float a,float o){(void)c;(void)x;(void)y;(void)w;(void)h;(void)r;(void)g;(void)b;(void)a;(void)o;draws++;}
static vise_status_t VISE_CALL unreg(void *c,vise_handle_t h) {(void)c;(void)h;unregs++;return VISE_OK;}
static vise_status_t VISE_CALL sub(void *c,vise_str_view_t n,vise_event_fn f,void *u,vise_handle_t*h){(void)c;(void)n;(void)f;(void)u;*h=(vise_handle_t){next_id++,1};return VISE_OK;}
static vise_status_t VISE_CALL pub(void*c,vise_str_view_t n,vise_str_view_t p,uint32_t f){(void)c;(void)p;(void)f;assert(n.len>0);events++;return VISE_OK;}
static vise_status_t VISE_CALL capability(void*c,vise_str_view_t n,int32_t *p){(void)c;assert(n.len==10);*p=1;return VISE_OK;}
static vise_status_t VISE_CALL regpause(void*c,const vise_pause_entry_desc_v1*d,vise_handle_t*h){(void)c; desc=*d;assert(d->flags==VISE_PAUSE_ENTRY_FLAG_TOP_LEVEL);assert(d->label.len==8);*h=(vise_handle_t){next_id++,1};return VISE_OK;}
static vise_status_t VISE_CALL setactive(void*c,vise_handle_t h,int32_t a){(void)c;assert(h.id!=0);if(a)activations++;return VISE_OK;}
static vise_status_t VISE_CALL returnentry(void*c,vise_handle_t h){(void)c;assert(h.id!=0);returns++;return VISE_OK;}
static void VISE_CALL logline(void*c,vise_log_level_t l,vise_str_view_t m){(void)c;(void)l;printf("%.*s\n",(int)m.len,m.data);}
int main(void){
    vise_host_api_v1 host={0}; host.size=sizeof(host);host.abi_major=1;host.abi_minor=10;
    host.log=logline;host.register_tick=regtick;host.unregister_tick=unreg;host.register_hud=reghud;host.unregister_hud=unreg;
    host.subscribe_event=sub;host.unsubscribe_event=unreg;host.emit_event=pub;host.query_capability=capability;
    host.register_pause_entry=regpause;host.unregister_pause_entry=unreg;
    host.set_pause_page_active=setactive;host.return_to_pause_entry=returnentry;
    vise_plugin_info_v1 info={0};
    assert(vise_plugin_init(&host,&info)==VISE_OK);
    on_tick(0,0.1);
    assert(vise_handle_valid(entry));assert(desc.on_select && desc.on_command);
    assert(desc.on_select(0,entry)==0 && !atomic_load(&active)); // no live Lua
    on_event((void*)1,sv("fieldkit.pause.ready"),(vise_str_view_t){0});
    atomic_store(&ready_at,clock_ms()-60000);
    assert(desc.on_select(0,entry)==1 && atomic_load(&active) && activations==1); // pause can stop ticks
    vise_draw_api_v1 draw={0};draw.size=sizeof(draw);draw.viewport_width=1920;draw.viewport_height=1080;draw.draw_rect=drawrect;
    atomic_store(&active_at,clock_ms()-1000);
    assert(draw_callback);draw_callback(0,&draw);assert(draws>10);
    int rate=0;for(int i=0;i<FK_COUNT;i++)if(!strcmp(fk_rows[i].id,"xpRate"))rate=i;
    int prior=atomic_load(&values[rate]);assert(edit(rate,1));assert(atomic_load(&values[rate])==prior+25);
    vise_pause_command_v1 command={0};
    assert(desc.on_command(0,entry,&command)==1);
    on_event((void*)2,sv("fieldkit.pause.alive"),(vise_str_view_t){0});
    on_event((void*)3,sv("fieldkit.pause.close"),(vise_str_view_t){0});
    assert(!atomic_load(&active)&&returns==1);
    assert(desc.on_select(0,entry)==1);
    on_event((void*)2,sv("fieldkit.pause.alive"),(vise_str_view_t){0});
    atomic_store(&active_at,clock_ms()-4000);
    assert(desc.on_command(0,entry,&command)==1);
    assert(atomic_load(&active)&&!atomic_load(&acknowledged)); // native fallback after stalled Lua
    draws=0;draw_callback(0,&draw);assert(draws>10);
    on_event((void*)3,sv("fieldkit.pause.close"),(vise_str_view_t){0});
    assert(!atomic_load(&active)&&returns==2);
    assert(desc.on_select(0,entry)==1);
    atomic_store(&active_at,clock_ms()-9000);on_tick(0,0.1);
    assert(!atomic_load(&active)&&returns==3);
    vise_plugin_shutdown(&host);
    assert(!api&&unregs==8&&events>=7);
    puts("PASS native pause bridge: registration, selection, Lua readiness, command capture, timeout, close and cleanup");
    return 0;
}
