// VISE 1.0 opt-in local Menu Control pipe. No game memory or input emulation.
#include "vise.h"
#include <stdatomic.h>
typedef unsigned int DWORD;
typedef void *Handle;
extern Handle CreateFileA(const char*,DWORD,DWORD,void*,DWORD,DWORD,Handle);
extern int WriteFile(Handle,const void*,DWORD,DWORD*,void*);
extern int ReadFile(Handle,void*,DWORD,DWORD*,void*);
extern int PeekNamedPipe(Handle,void*,DWORD,DWORD*,DWORD*,DWORD*);
extern int CloseHandle(Handle);
extern DWORD GetTickCount(void);
static const vise_host_api_v1 *api;
static vise_handle_t events[3],tick;
static Handle pipe;
static atomic_int requested;
static int phase,goal;
static DWORD used,start,after;
static char data[131072],cmd[256];
static unsigned length(const char *s){unsigned n=0;while(s[n])++n;return n;}
static vise_str_view_t sv(const char*s){return (vise_str_view_t){s,length(s)};}
static const char *find(const char*s,const char*part){
 if(!s)return 0;
 for(;*s;s++){unsigned i=0;while(part[i]&&s[i]==part[i])i++;if(!part[i])return s+i;}return 0;
}
static char *add(char*d,const char*s){while(*s)*d++=*s++;*d=0;return d;}
// Only accept the exact Camera page row. Never guess a numeric row index.
static int row(char*s,int want){
 const char*p=find(s,"\"rows\":[");
 while((p=find(p,"\"id\":"))){
  char *end=(char*)find(p,"}");if(!end)return -1;
  end[-1]=0;
  int target=find(p,"\"label\":\"First-Person View\"")!=0;
  if(target){
   const char*v=find(p,"\"value\":");
   int on=v&&find(v,"true")==v+4?1:v&&find(v,"false")==v+5?0:-1;
   if(on<0||want<0||want==on)return on;
   char*d=add(cmd,"{\"cmd\":\"toggle\",\"row_id\":");
   int quoted=*p=='"';if(quoted)*d++=*p++;
   unsigned n=0;
   while(*p && *p!='"' && *p!=','){
    char c=*p++;if(++n>128||!((c>='0'&&c<='9')||(quoted&&((c>='a'&&c<='z')||(c>='A'&&c<='Z')||c=='_'||c=='-'||c=='/'||c=='.'))))return -1;
    *d++=c;
   }
   if(!n||(quoted?*p!='"':*p!=','))return -1;
   if(quoted)*d++='"';
   add(d,want?",\"value\":true}\n":",\"value\":false}\n");return 2;
  }
  p=end;
 }
 return -1;
}
static void drop(void){if(pipe)CloseHandle(pipe);pipe=0;used=0;}
static void finish(const char *event){
 drop();phase=0;api->emit_event(api->ctx,sv(event),(vise_str_view_t){0},VISE_EVENT_EMIT_DEFERRED);
}
static void receive(void*u,vise_str_view_t n,vise_str_view_t p){atomic_store(&requested,(int)(uintptr_t)u);}
static void update(void*u,double dt){
 int q=atomic_exchange(&requested,0);
 if(!phase){if(!q)return;goal=q-2;phase=1;start=GetTickCount();after=0;}
 DWORD now=GetTickCount();
 if(now-start>3000){finish("fieldkit.view.failed");return;}
 if(after&&(int)(now-after)<0)return;
 after=0;
 if(!pipe){
  Handle h=CreateFileA("\\\\.\\pipe\\VISE-Menu-Control",0xc0000000,0,0,3,0x00100000,0);
  if(h==(Handle)(intptr_t)-1){
   if(now-start<450){after=now+60;return;}
   finish("fieldkit.view.unavailable");return;
  }
  pipe=h;
  const char*s=phase==2?cmd:"{\"cmd\":\"list_rows\",\"page\":\"camera\",\"limit\":64}\n";
  DWORD n=0;
  if(!WriteFile(pipe,s,length(s),&n,0)||n!=length(s))finish("fieldkit.view.failed");
  return;
 }
 DWORD avail=0,n=0;
 int live=PeekNamedPipe(pipe,0,0,0,&avail,0);
 if(live&&!avail)return;
 if(live){
  if(avail>=sizeof(data)-used){finish("fieldkit.view.failed");return;}
  ReadFile(pipe,data+used,avail,&n,0);if(!n){finish("fieldkit.view.failed");return;}
  used+=n;data[used]=0;if(!find(data,"\n"))return;
 }
 if(!used||!find(data,"\"ok\":true")){finish("fieldkit.view.failed");return;}
 drop();
 if(phase==2){phase=3;after=now+200;return;}
 int result=row(data,phase==1?goal:-1);
 if(result==2){phase=2;after=now+40;return;}
 if(result<0||(goal>=0&&result!=goal))finish("fieldkit.view.failed");
 else finish(result?"fieldkit.view.on":"fieldkit.view.off");
}
static void release(void){
 if(!api)return;
 if(vise_handle_valid(tick))api->unregister_tick(api->ctx,tick);
 for(int i=0;i<3;i++){if(vise_handle_valid(events[i]))api->unsubscribe_event(api->ctx,events[i]);events[i]=(vise_handle_t){0};}
 tick=(vise_handle_t){0};drop();phase=0;requested=0;api=0;
}
VISE_PLUGIN_ENTRY(const vise_host_api_v1*h,vise_plugin_info_v1*i){
 if(!h||!i||h->abi_major!=1||h->abi_minor<10||h->size<sizeof(*h)||!h->emit_event||!h->subscribe_event||!h->unsubscribe_event||!h->register_tick||!h->unregister_tick)return VISE_ERR_NOT_SUPPORTED;
 if(api)return VISE_ERR_ALREADY_REGISTERED;
 api=h;
 for(int k=0;k<3;k++)if(h->subscribe_event(h->ctx,sv(k==0?"fieldkit.view.read":k==1?"fieldkit.view.disable":"fieldkit.view.enable"),receive,(void*)(uintptr_t)(k+1),&events[k])!=VISE_OK){release();return VISE_ERR_UNAVAILABLE;}
 if(h->register_tick(h->ctx,update,0,&tick)!=VISE_OK){release();return VISE_ERR_UNAVAILABLE;}
 *i=(vise_plugin_info_v1){sizeof(*i),1,10,sv("FieldKit View"),sv("1.0.9b"),sv("FieldKit")};return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*h){if(h==api)release();}
