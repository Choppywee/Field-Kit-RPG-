// FieldKit 0.9.1e: existing-weapon trunk-storage transaction bridge.
// Native list ABI adapted from Deep Pockets (MIT), src/game.cpp changeGuns.
// See docs/DEEP-POCKETS-MIT-LICENSE.txt and THIRD_PARTY.md.
// No game memory writes, hooks, weapon grants, or guessed script-GC pointers.
#include "vise.h"
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#include <stddef.h>

#define GET_PLAYER_PED UINT64_C(0x6471F11FF69D8A77)
#define FADED_IN UINT64_C(0x0430B50DC8065BD9)
#define GET_INV UINT64_C(0x5C09919CEC2DCB5D)
#define GET_RECORD UINT64_C(0x3B546F7668FF1710)
#define CARRYING UINT64_C(0x2BD74AAD0D65E791)
#define CAN_EQUIP UINT64_C(0x080ED752EDC9FB6E)
#define HAS_SPACE UINT64_C(0xD1850149DD0BAE01)
#define STORAGE UINT64_C(0xFC28595CA0088AF6)
#define GUN_SLOT UINT32_C(0x7A78C04D)
#define WEAPONS_CONTAINER UINT32_C(0x7A2BBA25)
#define TOKEN_LEN 88
#define RETAINED_LISTS 16
typedef struct { uint64_t lo, hi; } handle;
typedef struct { char token[TOKEN_LEN+1]; handle ped; uint8_t guid[16]; uint32_t inventory, item; } request;
typedef struct { uint64_t header; int32_t inventory; uint8_t guid[16]; int32_t direction; uint8_t draw, unused[15]; } storage_entry;
typedef struct {
    uint64_t header; uint32_t count, capacity, stride, one; uint64_t spare[2];
    storage_entry *at[16]; storage_entry entries[16];
} storage_list;
_Static_assert(sizeof(storage_entry)==0x30 && offsetof(storage_entry,guid)==0x0c && offsetof(storage_entry,direction)==0x1c && offsetof(storage_entry,draw)==0x20,"storage entry ABI");
_Static_assert(offsetof(storage_list,count)==8 && offsetof(storage_list,stride)==0x10 && offsetof(storage_list,at)==0x28,"storage list ABI");

static const vise_host_api_v1 *api;
static vise_handle_t tick_id, sub_id, cancel_id;
static request pending;
static int has_pending;
// Request data must survive deferred engine consumption. Do not reuse a list
// for at least 30 seconds, regardless of the Luau overlay's lifetime.
static storage_list retained[RETAINED_LISTS];
static double used_until[RETAINED_LISTS], clock_s;
static vise_str_view_t sv(const char *s){return (vise_str_view_t){s,strlen(s)};}
static int invoke(uint64_t hash,vise_native_ctx_v1 *c){
    c->size=sizeof(*c);return api->invoke_native(api->ctx,hash,c)==VISE_OK;
}
static int yes(const vise_native_ctx_v1 *c){return c->return_count>0&&(c->returns[0]&255)!=0;}
static int target_ok(void){
    vise_target_image_info_v1 img={0};img.size=sizeof img;
    return api->target_image(api->ctx,&img)==VISE_OK&&img.base_address&&img.build.len==7&&img.build.data&&!memcmp(img.build.data,"1.0.2.1",7);
}
static int nibble(char c){
    if(c>='0'&&c<='9')return c-'0';
    if(c>='a'&&c<='f')return c-'a'+10;
    if(c>='A'&&c<='F')return c-'A'+10;
    return -1;
}
static int bytes(const char *s,void *out,size_t n){
    uint8_t *p=out; for(size_t i=0;i<n;i++){int a=nibble(s[2*i]),b=nibble(s[2*i+1]);if(a<0||b<0)return 0;p[i]=(uint8_t)(16*a+b);}return 1;
}
static uint32_t hex32(const char *p){uint32_t n=0;for(int i=0;i<8;i++)n=(n<<4)|(uint32_t)nibble(p[i]);return n;}
static uint32_t record_u32(const uint8_t *r,size_t off){uint32_t n;memcpy(&n,r+off,4);return n;}
static int token_from_json(vise_str_view_t s,char out[TOKEN_LEN+1]){
    if(!s.data||s.len<99||s.len>256)return 0;
    const char *p=s.data,*end=p+s.len;
    while(end-p>=6&&memcmp(p,"\"data\"",6))p++;
    if(end-p<6)return 0;
    p+=6;while(p<end&&(*p==' '||*p=='\t'||*p=='\r'||*p=='\n'))p++;
    if(p>=end||*p++!=':')return 0;
    while(p<end&&(*p==' '||*p=='\t'||*p=='\r'||*p=='\n'))p++;
    if(p>=end||*p++!='"'||end-p<TOKEN_LEN+1||p[TOKEN_LEN]!='"')return 0;
    for(size_t i=0;i<TOKEN_LEN;i++)if(nibble(p[i])<0)return 0;
    memcpy(out,p,TOKEN_LEN);out[TOKEN_LEN]=0;return 1;
}
static int parse(vise_str_view_t s,request *r){
    memset(r,0,sizeof *r);
    if(!token_from_json(s,r->token)||!bytes(r->token+8,&r->ped,16)||!bytes(r->token+40,r->guid,16))return 0;
    r->inventory=hex32(r->token+72);r->item=hex32(r->token+80);
    uint8_t zero[16]={0};
    return (r->ped.lo||r->ped.hi)&&memcmp(r->guid,zero,16)&&r->item&&r->inventory&&r->inventory!=UINT32_MAX;
}
static void respond(const request *r,int accepted,const char *reason){
    char json[200],line[170];
    snprintf(json,sizeof json,"{\"data\":\"%s\",\"accepted\":%s,\"reason\":\"%s\"}",r->token,accepted?"true":"false",reason);
    snprintf(line,sizeof line,"FieldKit Locker: %s item=%08X inv=%08X",reason,r->item,r->inventory);
    api->log(api->ctx,accepted?VISE_LOG_INFO:VISE_LOG_WARN,sv(line));
    api->emit_event(api->ctx,sv("fieldkit.locker.result"),sv(json),VISE_EVENT_EMIT_DEFERRED);
}
static int record(uint32_t inv,const uint8_t guid[16],uint8_t out[128]){
    // The script GUID converter consumes 16 bytes. Keep aligned padding.
    _Alignas(16) uint8_t id[32]={0}; memcpy(id,guid,16);memset(out,0,128);
    vise_native_ctx_v1 c={0};c.arg_count=4;c.args[0]=inv;c.args[1]=(uintptr_t)id;c.args[2]=(uintptr_t)out;c.args[3]=0;
    return invoke(GET_RECORD,&c)&&yes(&c);
}
static int weapon_check(uint64_t native,const request *r){
    _Alignas(16) uint8_t id[32]={0};memcpy(id,r->guid,16);
    vise_native_ctx_v1 c={0};c.arg_count=3;c.args[0]=r->ped.lo;c.args[1]=r->ped.hi;c.args[2]=(uintptr_t)id;
    return invoke(native,&c)&&yes(&c);
}
static void process(const request *r){
    if(!target_ok()){respond(r,0,"unsupported_build");return;}
    vise_native_ctx_v1 c={0};
    if(!invoke(FADED_IN,&c)||!yes(&c)){respond(r,0,"screen_not_ready");return;}
    c=(vise_native_ctx_v1){0};
    if(!invoke(GET_PLAYER_PED,&c)||c.return_count<2||c.returns[0]!=r->ped.lo||c.returns[1]!=r->ped.hi){respond(r,0,"player_changed");return;}
    c=(vise_native_ctx_v1){0};c.arg_count=2;c.args[0]=r->ped.lo;c.args[1]=r->ped.hi;
    if(!invoke(GET_INV,&c)||c.return_count<1||(uint32_t)c.returns[0]!=r->inventory){respond(r,0,"inventory_changed");return;}
    _Alignas(16) uint8_t item[128],parent[128];
    if(!record(r->inventory,r->guid,item)||record_u32(item,0x10)!=r->item||record_u32(item,0x24)!=GUN_SLOT||
       memcmp(item,r->guid,16)||!record(r->inventory,item+0x14,parent)||record_u32(parent,0x10)!=WEAPONS_CONTAINER){
        respond(r,0,"not_verified_weapon_container");return;
    }
    c=(vise_native_ctx_v1){0};c.arg_count=3;c.args[0]=r->ped.lo;c.args[1]=r->ped.hi;c.args[2]=r->item;
    if(invoke(CARRYING,&c)&&yes(&c)){respond(r,1,"already_carried");return;}
    if(!weapon_check(HAS_SPACE,r)||!weapon_check(CAN_EQUIP,r)){respond(r,0,"native_slot_or_equip_refused");return;}
    unsigned idx=0;while(idx<RETAINED_LISTS&&used_until[idx]>clock_s)idx++;
    if(idx==RETAINED_LISTS){respond(r,0,"storage_bridge_busy");return;}
    storage_list *l=&retained[idx];memset(l,0,sizeof *l);
    l->count=l->capacity=l->one=1;l->stride=8;l->at[0]=&l->entries[0];
    storage_entry *e=l->at[0];e->inventory=(int32_t)r->inventory;
    memcpy(e->guid,r->guid,16);e->direction=2;e->draw=1;
    // This is the exact stock trunk operation: take one existing weapon;
    // no put-away entries, no weapon creation, no remote character operation.
    used_until[idx]=clock_s+30.0;
    c=(vise_native_ctx_v1){0};c.arg_count=5;c.args[0]=r->ped.lo;c.args[1]=r->ped.hi;
    c.args[2]=c.args[3]=0;c.args[4]=(uintptr_t)l;
    const int ok=invoke(STORAGE,&c)&&yes(&c);
    respond(r,ok,ok?"storage_transaction_accepted":"storage_transaction_refused");
}
static void VISE_CALL on_request(void *u,vise_str_view_t n,vise_str_view_t payload){
    (void)u;(void)n;request r;if(!parse(payload,&r))return;
    if(has_pending){respond(&r,0,"storage_bridge_busy");return;}
    pending=r;has_pending=1;
}
static void VISE_CALL on_cancel(void *u,vise_str_view_t n,vise_str_view_t payload){
    (void)u;(void)n;char t[TOKEN_LEN+1];
    if(has_pending&&token_from_json(payload,t)&&!memcmp(t,pending.token,TOKEN_LEN))has_pending=0;
}
static void VISE_CALL on_tick(void *u,double dt){
    (void)u;if(dt>0&&dt<=1)clock_s+=dt;
    if(!api||!has_pending)return;
    request r=pending;has_pending=0;process(&r);
}
static void release(void){
    if(!api)return;
    if(vise_handle_valid(tick_id))api->unregister_tick(api->ctx,tick_id);
    if(vise_handle_valid(sub_id))api->unsubscribe_event(api->ctx,sub_id);
    if(vise_handle_valid(cancel_id))api->unsubscribe_event(api->ctx,cancel_id);
    tick_id=sub_id=cancel_id=(vise_handle_t){0};has_pending=0;api=0;
}
VISE_PLUGIN_ENTRY(const vise_host_api_v1 *host,vise_plugin_info_v1 *info){
    if(!host||!info||host->abi_major!=1||host->abi_minor<3||host->size<offsetof(vise_host_api_v1,emit_event)+sizeof(host->emit_event))return VISE_ERR_ABI_MISMATCH;
    if(!host->target_image||!host->invoke_native||!host->subscribe_event||!host->unsubscribe_event||!host->register_tick||!host->unregister_tick||!host->emit_event||!host->log)return VISE_ERR_NOT_SUPPORTED;
    if(api)return VISE_ERR_ALREADY_REGISTERED;
    api=host;has_pending=0;
    if(api->subscribe_event(api->ctx,sv("fieldkit.locker.take"),on_request,0,&sub_id)!=VISE_OK||
       api->subscribe_event(api->ctx,sv("fieldkit.locker.cancel"),on_cancel,0,&cancel_id)!=VISE_OK||
       api->register_tick(api->ctx,on_tick,0,&tick_id)!=VISE_OK){release();return VISE_ERR_UNAVAILABLE;}
    *info=(vise_plugin_info_v1){sizeof *info,1,3,sv("FieldKit Locker"),sv("0.9.1e"),sv("FieldKit")};
    api->log(api->ctx,VISE_LOG_INFO,sv("FieldKit Locker: native storage bridge loaded"));
    return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1 *host){if(host==api)release();}
