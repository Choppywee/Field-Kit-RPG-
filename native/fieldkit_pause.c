// FieldKit 1.0 — pause row handoff + independent render-thread fallback.
// Only public VISE ABI; no game-address calls or patches. Native fallback
// edits the same persisted configuration through deferred events.
#include "vise.h"
#include "settings_schema.h"
#include <stdatomic.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <xinput.h>
static uint64_t clock_ms(void) { return GetTickCount64(); }
#else
#include <time.h>
static uint64_t clock_ms(void) { struct timespec ts; timespec_get(&ts,TIME_UTC); return (uint64_t)ts.tv_sec*1000+(uint64_t)ts.tv_nsec/1000000; }
#endif
static const vise_host_api_v1 *api;
static vise_handle_t entry,tick_handle,hud_handle,ready_sub,alive_sub,close_sub,unready_sub,snapshot_sub;
static atomic_uint_fast64_t ready_at,active_at,render_at;
static atomic_bool active,acknowledged,want_close;
static atomic_uint serial;
static atomic_int values[sizeof(fk_rows)/sizeof(fk_rows[0])];
static uint64_t retry_at;
static vise_str_view_t sv(const char *s) { return (vise_str_view_t){s,strlen(s)}; }
static void say(vise_log_level_t level,const char *s) { if(api) api->log(api->ctx,level,sv(s)); }
static int recent(uint64_t last,uint64_t ms) { uint64_t now=clock_ms(); return last && now>=last && now-last<=ms; }
static void emit(const char *name,const char *payload,uint32_t flags) { if(api) api->emit_event(api->ctx,sv(name),payload?sv(payload):(vise_str_view_t){0},flags); }
static void close_page(int restore) {
    if (!atomic_exchange(&active,0)) return;
    atomic_store(&want_close,0);
    if (api && vise_handle_valid(entry)) {
        if (restore) {
            if(api->return_to_pause_entry(api->ctx,entry)!=VISE_OK)
                api->set_pause_page_active(api->ctx,entry,0);
        } else api->set_pause_page_active(api->ctx,entry,0);
    }
    emit("fieldkit.pause.closed",NULL,0);
}
static int32_t VISE_CALL on_select(void *user,vise_handle_t id) {
    (void)user;
    // Sticky script readiness is intentional: real pause can stop game ticks
    // for arbitrarily long periods. Explicit script unload clears readiness.
    if(!api || !atomic_load(&ready_at)) {
        say(VISE_LOG_WARN,"FieldKit: control center script unavailable; F6 after returning to gameplay");
        return 0;
    }
    if(api->set_pause_page_active(api->ctx,id,1)!=VISE_OK) {
        say(VISE_LOG_WARN,"FieldKit: pause page ownership refused; use F6");
        return 0;
    }
    atomic_store(&active_at,clock_ms()); atomic_store(&render_at,0);
    atomic_store(&acknowledged,0); atomic_store(&want_close,0);
    atomic_fetch_add(&serial,1); atomic_store(&active,1);
    // Synchronous if on script thread, automatically deferred otherwise.
    emit("fieldkit.pause.open",NULL,0);
    say(VISE_LOG_INFO,"FieldKit: pause selected, control center requested");
    return 1;
}
#ifdef _WIN32
static DWORD (WINAPI *xget)(DWORD,XINPUT_STATE*);
static HMODULE xinput_owned;
static int foreground(void) {
    DWORD pid=0; HWND w=GetForegroundWindow();
    if(w) GetWindowThreadProcessId(w,&pid);
    return pid==GetCurrentProcessId();
}
static int held(int vk) { return foreground() && (GetAsyncKeyState(vk)&0x8000)!=0; }
static WORD buttons(void) {
    XINPUT_STATE s={0};
    if(!foreground() || !xget) return 0;
    for(DWORD i=0;i<4;i++) if(xget(i,&s)==ERROR_SUCCESS) return s.Gamepad.wButtons;
    return 0;
}
static int back_held(void) { return held(VK_ESCAPE) || held(VK_BACK) || (buttons()&XINPUT_GAMEPAD_B); }
#else
static int back_held(void) { return 0; }
#endif
static int32_t VISE_CALL on_command(void *user,vise_handle_t id,const vise_pause_command_v1 *cmd) {
    (void)user;(void)id;(void)cmd;
    if(!atomic_load(&active)) return 0;
    if(atomic_load(&want_close) || (!atomic_load(&acknowledged) && back_held())) { close_page(1); return 1; }
    if(atomic_load(&acknowledged) && !recent(atomic_load(&active_at),1500)) atomic_store(&acknowledged,0);
    return 1;
}
static void on_snapshot(vise_str_view_t payload) {
    // Strict bounded numeric array emitted by our Lua settings model.
    // No allocation or unsafe read; don't replace values during a fallback edit.
    if(atomic_load(&active) || !payload.data || payload.len>4096) return;
    int parsed[sizeof(fk_rows)/sizeof(fk_rows[0])];
    const char *p=payload.data,*end=p+payload.len;
    while(p<end && (*p==' '||*p=='\n')) p++;
    if(p==end || *p++!='[') return;
    for(int i=0;i<FK_COUNT;i++) {
        while(p<end && (*p==' '||*p=='\n'||*p=='\r'||*p=='\t'))p++;
        int n=0,digits=0;
        while(p<end && *p>='0' && *p<='9' && digits<8) {n=n*10+*p++-'0';digits++;}
        if(!digits || n<fk_rows[i].min || n>fk_rows[i].max) return;
        parsed[i]=n;
        while(p<end && (*p==' '||*p=='\n'||*p=='\r'||*p=='\t'))p++;
        if(p==end || *p++!=(i+1==FK_COUNT?']':',')) return;
    }
    for(int i=0;i<FK_COUNT;i++) atomic_store(&values[i],parsed[i]);
}
static void VISE_CALL on_event(void *user,vise_str_view_t name,vise_str_view_t payload) {
    (void)name;
    uintptr_t kind=(uintptr_t)user;
    if(kind==1) atomic_store(&ready_at,clock_ms());
    else if(kind==2 && atomic_load(&active)) { atomic_store(&active_at,clock_ms()); atomic_store(&acknowledged,1); }
    else if(kind==3) close_page(1);
    else if(kind==4) { atomic_store(&ready_at,0); close_page(1); }
    else if(kind==5) on_snapshot(payload);
}
static int first(int page) {for(int i=0;i<FK_COUNT;i++) if(fk_rows[i].page==page) return i;return 0;}
static int last(int page) {int i=first(page);while(i+1<FK_COUNT && fk_rows[i+1].page==page)i++;return i;}
static int edit(int row,int delta) {
    if(row<0||row>=FK_COUNT)return 0;
    const fk_row *r=&fk_rows[row]; int v=atomic_load(&values[row]);
    if(r->kind==0) v=!v;
    else if(r->kind<3) { v+=delta*r->step; if(v<r->min)v=r->min;if(v>r->max)v=r->max; }
    else {
        int accepted=0;
        for(int n=0;n<=r->max-r->min;n++){
            v+=delta*r->step;if(v<r->min)v=r->max;if(v>r->max)v=r->min;
            const char *val=r->kind==3?fk_keys[v-1]:fk_pads[v-1];
            if(r->kind==3 && ((!strcmp(val,"F6")&&strcmp(r->id,"settings"))||(!strcmp(val,"F11")&&strcmp(r->id,"stop"))))continue;
            int dup=0;
            if(v!=1)for(int i=first(r->page);i<=last(r->page);i++)
                if(i!=row&&!strcmp(r->detail,fk_rows[i].detail)&&atomic_load(&values[i])==v){dup=1;break;}
            if(!dup){accepted=1;break;}
        }
        if(!accepted)return 0;
    }
    atomic_store(&values[row],v);
    char payload[64]; snprintf(payload,sizeof(payload),"[%d,%d]",row+1,v);
    emit("fieldkit.pause.edit",payload,VISE_EVENT_EMIT_DEFERRED);
    return 1;
}
static void rect(const vise_draw_api_v1*d,float x,float y,float w,float h,float r,float g,float b,float a,float round) {
    float sc=d->viewport_width/1600.f,hs=d->viewport_height/900.f;if(hs<sc)sc=hs;
    float ox=(d->viewport_width-1600*sc)/2,oy=(d->viewport_height-900*sc)/2;
    d->draw_rect(d->ctx,ox+x*sc,oy+y*sc,w*sc,h*sc,r,g,b,a,round*sc);
}
static void label(const vise_draw_api_v1*d,float x,float y,const char*t,float sz,int bold,float r,float g,float b,int align) {
    float sc=d->viewport_width/1600.f,hs=d->viewport_height/900.f;if(hs<sc)sc=hs;
    float ox=(d->viewport_width-1600*sc)/2,oy=(d->viewport_height-900*sc)/2;
    if(d->size>=offsetof(vise_draw_api_v1,draw_text_px)+sizeof(d->draw_text_px)&&d->draw_text_px)
        d->draw_text_px(d->ctx,ox+x*sc,oy+y*sc,sv(t),sz*sc,bold?2:0,r,g,b,1,align);
    else if(d->draw_text)d->draw_text(d->ctx,ox+x*sc,oy+y*sc,sv(t),sz*sc/16,r,g,b,1,align);
}
static void VISE_CALL on_hud(void *user,const vise_draw_api_v1*d) {
    (void)user;
    if(atomic_load(&acknowledged) && !recent(atomic_load(&active_at),1500)) atomic_store(&acknowledged,0);
    if(!atomic_load(&active)||atomic_load(&acknowledged)||!d||!d->draw_rect||d->viewport_width<=0||d->viewport_height<=0)return;
    atomic_store(&render_at,clock_ms());
    // Give the richer Luau panel a short chance to take over. If the game has
    // stopped script ticks, the native panel remains usable independently.
    if(recent(atomic_load(&active_at),350))return;
    static unsigned seen;static int page=1,row=0,scroll=0;static unsigned oldInput=0;
    unsigned gen=atomic_load(&serial); if(gen!=seen){seen=gen;page=1;row=first(1);scroll=row;oldInput=~0u;}
    unsigned now=0;
#ifdef _WIN32
    WORD pad=buttons();
    if(held(VK_UP)||(pad&XINPUT_GAMEPAD_DPAD_UP))now|=1;
    if(held(VK_DOWN)||(pad&XINPUT_GAMEPAD_DPAD_DOWN))now|=2;
    if(held(VK_LEFT)||(pad&XINPUT_GAMEPAD_DPAD_LEFT))now|=4;
    if(held(VK_RIGHT)||(pad&XINPUT_GAMEPAD_DPAD_RIGHT))now|=8;
    if(held('Q')||(pad&XINPUT_GAMEPAD_LEFT_SHOULDER))now|=16;
    if(held('E')||(pad&XINPUT_GAMEPAD_RIGHT_SHOULDER))now|=32;
    if(held(VK_RETURN)||(pad&XINPUT_GAMEPAD_A))now|=64;
    if(held(VK_ESCAPE)||held(VK_BACK)||held(VK_F6)||(pad&XINPUT_GAMEPAD_B))now|=128;
#endif
    unsigned edge=now&~oldInput;oldInput=now;
    if(edge&128)atomic_store(&want_close,1);
    if(edge&16||edge&32){page=(page-1+(edge&16?6:1))%7+1;row=first(page);scroll=row;}
    else if(edge&1){if(--row<first(page))row=last(page);}
    else if(edge&2){if(++row>last(page))row=first(page);}
    else if(edge&4||edge&8){int delta=edge&4?-1:1;for(int n=0;n<1;n++)edit(row,delta);}
    else if((edge&64)&&fk_rows[row].kind==0)edit(row,1);
    if(row<scroll)scroll=row;if(row>scroll+7)scroll=row-7;
    d->draw_rect(d->ctx,0,0,d->viewport_width,d->viewport_height,.012f,.018f,.020f,.97f,0);
    rect(d,74,56,1452,788,.03f,.045f,.046f,1,6);
    rect(d,74,56,1452,5,.68f,.84f,.49f,1,0);
    label(d,110,80,"FIELDKIT",33,1,.68f,.84f,.49f,0);
    label(d,110,119,"CONTROL CENTER  /  SETTINGS",23,1,.91f,.94f,.89f,0);
    label(d,1490,83,"Native pause entry / fallback",15,1,.56f,.66f,.60f,2);
    label(d,1490,117,"Changes queued for next script tick",13,1,.56f,.66f,.60f,2);
    for(int i=1;i<=7;i++){
        float w=1380.0f/7.0f;
        float x=110+(i-1)*w;
        rect(d,x,169,w-8,46,i==page?.174f:.07f,i==page?.23f:.09f,i==page?.19f:.089f,1,4);
        if(i==page)rect(d,x,211,w-8,4,.68f,.84f,.49f,1,0);
        label(d,x+(w-8)/2,182,fk_pages[i-1],16,1,i==page?.68f:.56f,i==page?.84f:.66f,i==page?.49f:.60f,1);
    }
    rect(d,110,232,1380,489,.07f,.09f,.089f,1,5);
    for(int i=scroll;i<=last(page)&&i<scroll+8;i++){
        const fk_row*r=&fk_rows[i];float y=246+(i-scroll)*57;int v=atomic_load(&values[i]);char value[64];
        rect(d,126,y,1348,51,i==row?.174f:.103f,i==row?.23f:.128f,i==row?.19f:.122f,1,4);
        if(i==row)rect(d,126,y,4,51,.68f,.84f,.49f,1,0);
        label(d,144,y+7,r->label,18,1,.91f,.94f,.89f,0);
        label(d,144,y+29,r->detail,12,0,.56f,.66f,.60f,0);
        if(r->kind==0)snprintf(value,sizeof(value),"%s",v?"ON":"OFF");
        else if(r->kind==1)snprintf(value,sizeof(value),"x%.2f",v/100.0);
        else if(r->kind==2){
            if(!strcmp(r->id,"outbreakSpeed") && v>=0 && v<=2)snprintf(value,sizeof(value),"%s",(const char*[]){"SLOW","FAST","MIXED"}[v]);
            else if(!strcmp(r->id,"outbreakWeather") && v>=0 && v<=3)snprintf(value,sizeof(value),"%s",(const char*[]){"GAME","FOG","STORM","OVERCAST"}[v]);
            else snprintf(value,sizeof(value),"%d",v);
        }
        else snprintf(value,sizeof(value),"%s",r->kind==3?fk_keys[v-1]:fk_pads[v-1]);
        if(r->kind==1||r->kind==2){float f=(float)(v-r->min)/(float)(r->max-r->min);rect(d,945,y+21,330,7,.058f,.07f,.068f,1,3);if(f>0)rect(d,945,y+21,330*f,7,.68f,.84f,.49f,1,3);}
        label(d,1450,y+15,value,17,1,.68f,.84f,.49f,2);
    }
    label(d,800,762,"UP / DOWN SELECT  |  LEFT / RIGHT CHANGE  |  ENTER / A TOGGLE",15,1,.91f,.94f,.89f,1);
    label(d,110,806,"Q / E or LB / RB  SWITCH TAB",13,1,.56f,.66f,.60f,0);
    label(d,1490,806,"ESC / B BACK  |  F6 RECOVERY",13,1,.68f,.84f,.49f,2);
}
static void VISE_CALL on_tick(void *user,double dt) {
    (void)user;(void)dt;if(!api)return;
    if(atomic_load(&active)) {
        if(atomic_load(&want_close)) close_page(1);
        else if(!recent(atomic_load(&active_at),8000)&&!recent(atomic_load(&render_at),1000)) {
            close_page(1);say(VISE_LOG_WARN,"FieldKit: pause page timed out; stock input released");
        }
    }
    if(vise_handle_valid(entry)||clock_ms()<retry_at)return;
    retry_at=clock_ms()+2000;
    int32_t present=0;if(api->query_capability(api->ctx,sv("pause_menu"),&present)!=VISE_OK||!present)return;
    vise_pause_entry_desc_v1 desc={0};desc.size=sizeof(desc);desc.flags=VISE_PAUSE_ENTRY_FLAG_TOP_LEVEL;
    desc.label=sv("FieldKit");desc.on_select=on_select;desc.on_command=on_command;desc.icon_kind=VISE_PAUSE_ICON_DEFAULT;
    if(api->register_pause_entry(api->ctx,&desc,&entry)==VISE_OK&&vise_handle_valid(entry)){say(VISE_LOG_INFO,"FieldKit: native pause row registered");emit("fieldkit.pause.registered",NULL,VISE_EVENT_EMIT_DEFERRED);}
    else entry=(vise_handle_t){0};
}
static void release(void) {
    if(!api)return;close_page(0);
    if(vise_handle_valid(entry))api->unregister_pause_entry(api->ctx,entry);
    if(vise_handle_valid(tick_handle))api->unregister_tick(api->ctx,tick_handle);
    if(vise_handle_valid(hud_handle))api->unregister_hud(api->ctx,hud_handle);
    vise_handle_t subs[]={ready_sub,alive_sub,close_sub,unready_sub,snapshot_sub};
    for(int i=0;i<5;i++)if(vise_handle_valid(subs[i]))api->unsubscribe_event(api->ctx,subs[i]);
    entry=tick_handle=hud_handle=ready_sub=alive_sub=close_sub=unready_sub=snapshot_sub=(vise_handle_t){0};api=0;
#ifdef _WIN32
    xget=NULL;if(xinput_owned){FreeLibrary(xinput_owned);xinput_owned=NULL;}
#endif
}
VISE_PLUGIN_ENTRY(const vise_host_api_v1 *host,vise_plugin_info_v1 *info) {
    if(!host||!info||host->abi_major!=1||host->abi_minor<9||host->size<offsetof(vise_host_api_v1,return_to_pause_entry)+sizeof(host->return_to_pause_entry))return VISE_ERR_ABI_MISMATCH;
    if(!host->register_tick||!host->unregister_tick||!host->register_pause_entry||!host->unregister_pause_entry||!host->set_pause_page_active||!host->return_to_pause_entry||!host->subscribe_event||!host->unsubscribe_event||!host->emit_event||!host->query_capability||!host->log)return VISE_ERR_NOT_SUPPORTED;
    if(api)return VISE_ERR_ALREADY_REGISTERED;api=host;retry_at=0;
    atomic_store(&active,0);atomic_store(&ready_at,0);atomic_store(&active_at,0);atomic_store(&acknowledged,0);
    for(int i=0;i<FK_COUNT;i++)atomic_store(&values[i],fk_rows[i].initial);
#ifdef _WIN32
    HMODULE x=GetModuleHandleW(L"xinput1_4.dll");if(!x)x=GetModuleHandleW(L"xinput9_1_0.dll");
    if(!x){xinput_owned=LoadLibraryExW(L"xinput1_4.dll",NULL,LOAD_LIBRARY_SEARCH_SYSTEM32);x=xinput_owned;}
    if(x)xget=(void*)GetProcAddress(x,"XInputGetState");
#endif
    if(api->subscribe_event(api->ctx,sv("fieldkit.pause.ready"),on_event,(void*)1,&ready_sub)!=VISE_OK||
       api->subscribe_event(api->ctx,sv("fieldkit.pause.alive"),on_event,(void*)2,&alive_sub)!=VISE_OK||
       api->subscribe_event(api->ctx,sv("fieldkit.pause.close"),on_event,(void*)3,&close_sub)!=VISE_OK||
       api->subscribe_event(api->ctx,sv("fieldkit.pause.unready"),on_event,(void*)4,&unready_sub)!=VISE_OK||
       api->subscribe_event(api->ctx,sv("fieldkit.pause.snapshot"),on_event,(void*)5,&snapshot_sub)!=VISE_OK||
       api->register_tick(api->ctx,on_tick,0,&tick_handle)!=VISE_OK){release();return VISE_ERR_UNAVAILABLE;}
    if(api->register_hud&&api->unregister_hud)api->register_hud(api->ctx,on_hud,0,&hud_handle);
    *info=(vise_plugin_info_v1){sizeof(*info),1,9,sv("FieldKit Pause"),sv("0.9.6"),sv("FieldKit")};
    say(VISE_LOG_INFO,"FieldKit: pause bridge loaded (native fallback)");return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*host){if(host==api)release();}
