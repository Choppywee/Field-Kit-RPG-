// One MP3 graph per FieldKit process. The worker alone owns COM and the graph.
#include "vise.h"
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
typedef struct {int state,slot,loop,volume,in,out;} order;
static int parse(vise_str_view_t v,order *o){
    if(!v.data || v.len<20 || v.len>=96)return 0;
    char buf[96]; size_t n=0;
    for(size_t i=0;i<v.len;i++){
        char c=v.data[i];if(c==' '||c=='\t'||c=='\n'||c=='\r')continue;
        if(!c)return 0;
        buf[n++]=c;
    }
    buf[n]=0;int end=0;
    if(sscanf(buf,"{\"data\":\"%1d,%2d,%1d,%3d,%3d,%3d\"}%n",&o->state,&o->slot,&o->loop,&o->volume,&o->in,&o->out,&end)!=6||end!=(int)n)return 0;
    return o->state>=0&&o->state<=2&&o->slot>=1&&o->slot<=20&&o->loop>=0&&o->loop<=1&&o->volume>=0&&o->volume<=100&&o->in>=0&&o->in<=100&&o->out>=0&&o->out<=100;
}
static double fade(double level,int playing,order o,double seconds){
    int t=playing?o.in:o.out;
    if(!t)return playing?1:0;
    double delta=seconds*10/t;
    return playing?fmin(1,level+delta):fmax(0,level-delta);
}
static long gain(double amp){
    return amp<=.00001?-10000:(long)(2000*log10(amp));
}
// Bounded MPEG Layer III header check. The Windows decoder validates the stream.
static int mp3(FILE *f){
 if(!f)return 0;
 unsigned char b[10];
 if(fread(b,1,10,f)!=10)return 0;
 long skip=0;
 if(!memcmp(b,"ID3",3)){
  if(b[3]<2||b[3]>4)return 0;
  for(int i=6;i<10;i++){if(b[i]&128)return 0;skip=skip*128+b[i];}
  skip+=10+(b[3]==4&&(b[5]&16)?10:0);
 }
 if(fseek(f,skip,SEEK_SET))return 0;
 unsigned char h[4096];size_t len=fread(h,1,sizeof h,f);
 for(size_t i=0;i+4<=len;i++)
  if(h[i]==255&&(h[i+1]&230)==226&&(h[i+1]&24)!=8&&(h[i+2]&12)!=12&&(h[i+2]&240)!=240)return 1;
 return 0;
}
#ifdef _WIN32
#define COBJMACROS
#include <windows.h>
#include <dshow.h>
static const vise_host_api_v1 *api;
static vise_handle_t sub,tick;
static HANDLE worker,quit;
static CRITICAL_SECTION lock;
static order desired;
static ULONGLONG last;
static LONG volatile report;
static LONG sent;
static vise_str_view_t sv(const char *s){return (vise_str_view_t){s,strlen(s)};}
typedef struct {
 IGraphBuilder *graph;
 IMediaControl *control;
 IMediaSeeking *seek;
 IBasicAudio *audio;
 IMediaEvent *events;
 int running,ended;
 double level;
 long db;
 LONGLONG duration;
} track;
static void drop(track *t){
 if(t->control){IMediaControl_Stop(t->control);IMediaControl_Release(t->control);}
 if(t->seek)IMediaSeeking_Release(t->seek);
 if(t->audio)IBasicAudio_Release(t->audio);
 if(t->events)IMediaEvent_Release(t->events);
 if(t->graph)IGraphBuilder_Release(t->graph);
 *t=(track){0};
}
static int load(track *t,int slot){
 HMODULE mod;wchar_t path[32768];
 if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)(uintptr_t)&load,&mod))return 0;
 DWORD n=GetModuleFileNameW(mod,path,32768);
 if(!n||n>32690)return 0;
 wchar_t *end=wcsrchr(path,L'\\');if(!end)return 0;
 swprintf(end+1,64,L"fieldkit-soundtrack\\%02d.mp3",slot);
 WIN32_FILE_ATTRIBUTE_DATA attrs;
 if(!GetFileAttributesExW(path,GetFileExInfoStandard,&attrs)||attrs.nFileSizeHigh||attrs.nFileSizeLow<128||attrs.nFileSizeLow>536870912)return 0;
 FILE *f=_wfopen(path,L"rb");int playable=mp3(f);if(f)fclose(f);if(!playable)return 0;
 if(FAILED(CoCreateInstance(&CLSID_FilterGraph,NULL,CLSCTX_INPROC_SERVER,&IID_IGraphBuilder,(void**)&t->graph)))return 0;
 if(FAILED(IGraphBuilder_RenderFile(t->graph,path,NULL)))return 0;
 #define GET(type,field) if(FAILED(IGraphBuilder_QueryInterface(t->graph,&IID_##type,(void**)&t->field)))return 0
 GET(IMediaControl,control);GET(IMediaSeeking,seek);GET(IBasicAudio,audio);GET(IMediaEvent,events);
 if(FAILED(IMediaSeeking_GetDuration(t->seek,&t->duration))||t->duration<=0)return 0;
 t->db=-10000;
 return SUCCEEDED(IBasicAudio_put_Volume(t->audio,t->db));
}
#include "music_update.h"
static DWORD WINAPI render(void *unused){
 (void)unused;
 if(FAILED(CoInitializeEx(NULL,COINIT_MULTITHREADED))){InterlockedExchange(&report,-1);return 0;}
 track t={0};int slot=0;ULONGLONG before=GetTickCount64();
 while(WaitForSingleObject(quit,t.running?25:90)==WAIT_TIMEOUT){
  EnterCriticalSection(&lock);order o=desired;ULONGLONG stamp=last;LeaveCriticalSection(&lock);
  ULONGLONG now=GetTickCount64();double dt=fmin(.2,(now-before)*.001);before=now;
  if(now-stamp>3000&&o.state)o.state=2;
  if(!o.state||slot!=o.slot){drop(&t);slot=0;}
  if(o.state==1&&!slot){slot=o.slot;if(!load(&t,slot))drop(&t);}
  if(t.graph&&!update(&t,o,dt))drop(&t);
  InterlockedExchange(&report,!slot?0:!t.graph?-slot:slot+100*(t.ended?3:t.running?1:2));
 }
 drop(&t);CoUninitialize();return 0;
}
static void VISE_CALL receive(void *u,vise_str_view_t name,vise_str_view_t msg){
 (void)u;(void)name;order o;
 if(!parse(msg,&o))return;
 EnterCriticalSection(&lock);desired=o;last=GetTickCount64();LeaveCriticalSection(&lock);
}
static void VISE_CALL status(void *u,double dt){
 (void)u;(void)dt;LONG r=InterlockedCompareExchange(&report,0,0);
 if(r==sent)return;sent=r;
 char text[128];snprintf(text,sizeof text,"FieldKit Music: %s (slot %02d)",r<0?"missing MP3, decoder or audio error":r>=300?"finished":r>=200?"paused":r?"playing":"off",abs((int)r)%100);
 api->log(api->ctx,r<0?VISE_LOG_WARN:VISE_LOG_INFO,sv(text));
 char json[48];snprintf(json,sizeof json,"{\"state\":%d}",(int)r);
 api->emit_event(api->ctx,sv("fieldkit.music.status"),sv(json),VISE_EVENT_EMIT_DEFERRED);
}
static void release(void){
 if(vise_handle_valid(sub))api->unsubscribe_event(api->ctx,sub);
 if(vise_handle_valid(tick))api->unregister_tick(api->ctx,tick);
 if(quit)SetEvent(quit);
 if(worker){WaitForSingleObject(worker,INFINITE);CloseHandle(worker);}
 if(quit)CloseHandle(quit);
 quit=worker=NULL;sub=tick=(vise_handle_t){0};DeleteCriticalSection(&lock);api=NULL;
}
VISE_PLUGIN_ENTRY(const vise_host_api_v1 *host,vise_plugin_info_v1 *info){
 if(!host||!info||host->abi_major!=1||host->abi_minor<3||host->size<offsetof(vise_host_api_v1,emit_event)+sizeof(host->emit_event))return VISE_ERR_ABI_MISMATCH;
 if(api)return VISE_ERR_ALREADY_REGISTERED;
 if(!host->subscribe_event||!host->unsubscribe_event||!host->register_tick||!host->unregister_tick||!host->log||!host->emit_event)return VISE_ERR_NOT_SUPPORTED;
 api=host;desired=(order){0};last=0;sent=report=0;
 InitializeCriticalSection(&lock);quit=CreateEventW(NULL,TRUE,FALSE,NULL);
 if(!quit||!(worker=CreateThread(NULL,0,render,NULL,0,NULL))||
 host->subscribe_event(host->ctx,sv("fieldkit.music"),receive,NULL,&sub)!=VISE_OK||
 host->register_tick(host->ctx,status,NULL,&tick)!=VISE_OK){release();return VISE_ERR_UNAVAILABLE;}
 *info=(vise_plugin_info_v1){sizeof(*info),1,3,sv("FieldKit Music"),sv("0.9.9r"),sv("FieldKit")};return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1 *host){if(api&&host==api)release();}
#endif
