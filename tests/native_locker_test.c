// Offline C ABI test for the exact native trunk list, not a live game test.
#include <assert.h>
#include <stdio.h>
#include "../native/fieldkit_locker.c"
static handle ped={0x1111222233334444ULL,0x5555666677778888ULL};
static uint8_t gun[16],parent_id[16];
static uint32_t inv=0xC0000003u,item_hash=0xD20C3144u;
static int supported=1,correct_parent=1,correct_item=1,space=1,can=1,already=0,accept=1,storage_calls=0,responses=0;
static char response[220];
static storage_list *last_list;
static void put32(uint8_t *p,size_t o,uint32_t n){memcpy(p+o,&n,4);}
static vise_status_t VISE_CALL target(void *c,vise_target_image_info_v1 *img){
    (void)c;img->base_address=1;img->build=sv(supported?"1.0.2.1":"9.9.9.9");return VISE_OK;
}
static vise_status_t VISE_CALL mock_native(void *ctx,uint64_t hash,vise_native_ctx_v1 *c){
    (void)ctx;assert(c->size==sizeof *c);
    c->return_count=1;c->returns[0]=1;
    switch(hash){
    case FADED_IN: break;
    case GET_PLAYER_PED:c->return_count=2;c->returns[0]=ped.lo;c->returns[1]=ped.hi;break;
    case GET_INV:assert(c->arg_count==2&&c->args[0]==ped.lo&&c->args[1]==ped.hi);c->returns[0]=inv;break;
    case GET_RECORD:{
        assert(c->arg_count==4&&(uint32_t)c->args[0]==inv&&c->args[3]==0);
        uint8_t *g=(void *)(uintptr_t)c->args[1],*out=(void *)(uintptr_t)c->args[2];memset(out,0,128);
        if(!memcmp(g,gun,16)){
            memcpy(out,gun,16);put32(out,0x10,correct_item?item_hash:1);
            memcpy(out+0x14,parent_id,16);put32(out,0x24,GUN_SLOT);
        }else if(!memcmp(g,parent_id,16)){memcpy(out,parent_id,16);put32(out,0x10,correct_parent?WEAPONS_CONTAINER:5);}
        else c->returns[0]=0;
        break;
    }
    case CARRYING:assert(c->arg_count==3&&(uint32_t)c->args[2]==item_hash);c->returns[0]=already;break;
    case HAS_SPACE:case CAN_EQUIP:assert(c->arg_count==3&&!memcmp((void*)(uintptr_t)c->args[2],gun,16));c->returns[0]=hash==HAS_SPACE?space:can;break;
    case STORAGE:{
        assert(c->arg_count==5&&c->args[0]==ped.lo&&c->args[1]==ped.hi&&c->args[2]==0&&c->args[3]==0);
        storage_list *l=(storage_list*)(uintptr_t)c->args[4];
        assert(l->count==1&&l->capacity==1&&l->stride==8&&l->one==1&&l->at[0]==&l->entries[0]);
        storage_entry *e=l->at[0];assert((uint32_t)e->inventory==inv&&e->direction==2&&e->draw==1&&!memcmp(e->guid,gun,16));
        assert(l!=last_list);last_list=l;storage_calls++;c->returns[0]=accept?1:UINT64_C(0x2E0000);break;
    }
    default:assert(!"unexpected native");
    }
    return VISE_OK;
}
static vise_status_t VISE_CALL emit(void *c,vise_str_view_t n,vise_str_view_t p,uint32_t flags){
    (void)c;assert(n.len==strlen("fieldkit.locker.result")&&flags==VISE_EVENT_EMIT_DEFERRED&&p.len<sizeof response);
    memcpy(response,p.data,p.len);response[p.len]=0;responses++;return VISE_OK;
}
static vise_status_t VISE_CALL sub(void *c,vise_str_view_t n,vise_event_fn f,void *u,vise_handle_t *h){(void)c;(void)n;(void)f;(void)u;static uint32_t id=1;*h=(vise_handle_t){id++,1};return VISE_OK;}
static vise_status_t VISE_CALL regtick(void *c,vise_tick_fn f,void *u,vise_handle_t *h){(void)c;(void)f;(void)u;*h=(vise_handle_t){10,1};return VISE_OK;}
static vise_status_t VISE_CALL unreg(void *c,vise_handle_t h){(void)c;(void)h;return VISE_OK;}
static void VISE_CALL logger(void*c,vise_log_level_t l,vise_str_view_t m){(void)c;(void)l;printf("%.*s\n",(int)m.len,m.data);}
static void encode(char *p,const void*src,size_t n){const uint8_t *b=src;for(size_t i=0;i<n;i++)sprintf(p+2*i,"%02X",b[i]);}
static void make_payload(char out[130],int nonce){
    char t[TOKEN_LEN+1];snprintf(t,9,"%08X",nonce);encode(t+8,&ped,16);encode(t+40,gun,16);
    snprintf(t+72,17,"%08X%08X",inv,item_hash);snprintf(out,130,"{\"data\":\"%s\"}",t);assert(strlen(out)==99);
}
static void request_one(int nonce){char payload[130];make_payload(payload,nonce);on_request(0,sv("fieldkit.locker.take"),sv(payload));on_tick(0,0.1);}
int main(void){
    memset(gun,0x47,16);memset(parent_id,0x50,16);
    vise_host_api_v1 host={0};host.size=sizeof host;host.abi_major=1;host.abi_minor=10;
    host.target_image=target;host.invoke_native=mock_native;host.emit_event=emit;host.subscribe_event=sub;host.unsubscribe_event=unreg;host.register_tick=regtick;host.unregister_tick=unreg;host.log=logger;
    vise_plugin_info_v1 info={0};assert(vise_plugin_init(&host,&info)==VISE_OK);
    request_one(1);assert(storage_calls==1&&strstr(response,"\"accepted\":true"));
    storage_list *kept=last_list;storage_entry prev=kept->entries[0];
    space=0;request_one(2);assert(storage_calls==1&&strstr(response,"native_slot_or_equip_refused"));space=1;
    correct_parent=0;request_one(3);assert(storage_calls==1&&strstr(response,"not_verified_weapon_container"));correct_parent=1;
    correct_item=0;request_one(4);assert(storage_calls==1&&strstr(response,"not_verified_weapon_container"));correct_item=1;
    supported=0;request_one(5);assert(storage_calls==1&&strstr(response,"unsupported_build"));supported=1;
    already=1;request_one(6);assert(storage_calls==1&&strstr(response,"already_carried"));already=0;
    accept=0;request_one(7);assert(storage_calls==2&&strstr(response,"storage_transaction_refused"));accept=1;
    assert(!memcmp(&prev,&kept->entries[0],sizeof prev));
    char p[130];make_payload(p,8);on_request(0,sv("fieldkit.locker.take"),sv(p));on_cancel(0,sv("fieldkit.locker.cancel"),sv(p));on_tick(0,0.1);assert(storage_calls==2);
    make_payload(p,9);p[20]='Z';on_request(0,sv("fieldkit.locker.take"),sv(p));on_tick(0,0.1);assert(storage_calls==2);
    make_payload(p,10);on_request(0,sv("fieldkit.locker.take"),sv(p));ped.lo++;on_tick(0,0.1);assert(storage_calls==2&&strstr(response,"player_changed"));ped.lo--;
    for(int i=0;i<14;i++)request_one(20+i);
    assert(storage_calls==16);
    request_one(40);assert(storage_calls==16&&strstr(response,"storage_bridge_busy"));
    assert(!memcmp(&prev,&kept->entries[0],sizeof prev));
    vise_plugin_shutdown(&host);
    puts("PASS native locker bridge: exact stock storage list, parent and item verification, signed inventory, one take, native bool refusal, cancellation, player check, retained memory, full-slot safety");
    return 0;
}
