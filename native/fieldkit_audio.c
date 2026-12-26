// FieldKit original local SFX bridge. VISE events only; no game audio hooks.
// Decode bounded, packaged mono PCM WAVs and mix on a Windows worker.
#include "vise.h"
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#define CLIP_COUNT 15
#define VOICE_COUNT 4
#define QUEUE_COUNT 16
#define RATE 44100
#define BLOCK (RATE/50)
#define BUFFERS 3
typedef struct {int16_t *data; size_t frames;} clip;
typedef struct {unsigned id, left, right;} request;
typedef struct {const clip *sound; size_t pos; unsigned left,right,id;} voice;
typedef struct {voice voices[VOICE_COUNT];} mixer;
static clip clips[CLIP_COUNT];
static void skipws(const char **p,const char *e){while(*p<e&&isspace((unsigned char)**p))++*p;}
// Only exact single-field JSON messages from the Luau event bus accepted.
static int parse(vise_str_view_t s,request *r){
    if(!s.data||s.len<10||s.len>64)return 0;
    const char *p=s.data,*e=p+s.len; skipws(&p,e);
    if(p>=e||*p++!='{')return 0;
    skipws(&p,e); if(e-p<6||memcmp(p,"\"data\"",6))return 0;p+=6;
    skipws(&p,e);if(p>=e||*p++!=':')return 0;
    skipws(&p,e);if(p>=e||*p++!='"')return 0;
    const char *start=p;while(p<e&&*p!='"')p++;
    if(p>=e)return 0;
    size_t n=(size_t)(p-start);++p;skipws(&p,e);
    if(p>=e||*p++!='}')return 0;
    skipws(&p,e);if(p!=e)return 0;
    if(n==4&&!memcmp(start,"keep",4))return 2;
    if(n==4&&!memcmp(start,"stop",4))return 3;
    if(n!=8)return 0;
    for(size_t i=0;i<n;i++)if(start[i]<'0'||start[i]>'9')return 0;
    r->id=(start[0]-'0')*10+start[1]-'0';
    r->left=(start[2]-'0')*100+(start[3]-'0')*10+start[4]-'0';
    r->right=(start[5]-'0')*100+(start[6]-'0')*10+start[7]-'0';
    return r->id<CLIP_COUNT&&r->left<=100&&r->right<=100&&(r->left||r->right);
}
static unsigned u16(const unsigned char *b){return (unsigned)b[0]|(unsigned)b[1]<<8;}
static uint32_t u32(const unsigned char *b){return (uint32_t)b[0]|(uint32_t)b[1]<<8|(uint32_t)b[2]<<16|(uint32_t)b[3]<<24;}
static int load_wav(FILE *f,clip *dst){
    unsigned char h[16]; int fmt=0;
    if(!f||fread(h,1,12,f)!=12||memcmp(h,"RIFF",4)||memcmp(h+8,"WAVE",4)||u32(h+4)>4000000)return 0;
    for(unsigned i=0;i<32;i++){
        if(fread(h,1,8,f)!=8)return 0;
        uint32_t n=u32(h+4);
        if(n>2000000)return 0;
        if(!memcmp(h,"fmt ",4)){
            if(n<16||fread(h,1,16,f)!=16)return 0;
            fmt=u16(h)==1&&u16(h+2)==1&&u32(h+4)==RATE&&u32(h+8)==RATE*2&&u16(h+12)==2&&u16(h+14)==16;
            n-=16;
        }else if(!memcmp(h,"data",4)){
            if(!fmt||n<2||n%2||n>RATE*2*10)return 0;
            int16_t *pcm=malloc(n);
            if(!pcm)return 0;
            if(fread(pcm,1,n,f)!=n){free(pcm);return 0;}
            dst->data=pcm;dst->frames=n/2;return 1;
        }
        if(fseek(f,(long)(n+(n&1)),SEEK_CUR))return 0;
    }
    return 0;
}
static int death(unsigned id){return id==7||id==8;}
static void play(mixer *m,request r){
    if(!clips[r.id].data)return;
    int slot=-1;unsigned quiet=201;
    for(int i=0;i<VOICE_COUNT;i++){
        voice *v=&m->voices[i];
        if(!v->sound){slot=i;break;}
        if(death(r.id)&&!death(v->id)&&v->left+v->right<quiet){quiet=v->left+v->right;slot=i;}
    }
    if(slot>=0)m->voices[slot]=(voice){&clips[r.id],0,r.left,r.right,r.id};
}
static int active(const mixer *m){for(int i=0;i<VOICE_COUNT;i++)if(m->voices[i].sound)return 1;return 0;}
static int16_t limit(int x){return (int16_t)(x<-32768?-32768:x>32767?32767:x);}
static void mix(mixer *m,int16_t *out,size_t n){
    for(size_t j=0;j<n;j++){
        int l=0,r=0;
        for(int k=0;k<VOICE_COUNT;k++){
            voice *v=&m->voices[k];if(!v->sound)continue;
            int s=v->sound->data[v->pos++];
            l+=s*(int)v->left/100;r+=s*(int)v->right/100;
            if(v->pos>=v->sound->frames)v->sound=NULL;
        }
        out[j*2]=limit(l);out[j*2+1]=limit(r);
    }
}
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <mmsystem.h>
#include <wchar.h>
static const vise_host_api_v1 *api;
static vise_handle_t event_id,tick_id;
static HANDLE worker,quit;
static CRITICAL_SECTION lock;
static int locked;
static request queue[QUEUE_COUNT];
static unsigned queued;
static int stop_requested;
static ULONGLONG keep_until;
static volatile LONG audio_state=0,loaded_count=0;
static LONG reported;
static vise_str_view_t sv(const char *s){return (vise_str_view_t){s,strlen(s)};}
static void VISE_CALL on_event(void *u,vise_str_view_t n,vise_str_view_t payload){
    (void)u;(void)n;request r={0};int op=parse(payload,&r);if(!op)return;
    EnterCriticalSection(&lock);
    if(op==3){queued=0;stop_requested=1;keep_until=0;}
    else if(op==2)keep_until=GetTickCount64()+1200;
    else if(keep_until>GetTickCount64()&&queued<QUEUE_COUNT)queue[queued++]=r;
    LeaveCriticalSection(&lock);
}
static void read_assets(void){
    HMODULE mod=NULL;wchar_t path[32768];
    if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,(LPCWSTR)(uintptr_t)&read_assets,&mod))return;
    DWORD n=GetModuleFileNameW(mod,path,(DWORD)(sizeof(path)/sizeof(*path)));
    if(!n||n>=32730)return;
    wchar_t *end=wcsrchr(path,L'\\');if(!end)return;end++;
    for(unsigned i=0;i<CLIP_COUNT;i++){
        swprintf(end,32,L"fieldkit-audio\\%02u.wav",i);
        FILE *f=_wfopen(path,L"rb");
        if(f){if(load_wav(f,&clips[i]))InterlockedIncrement(&loaded_count);fclose(f);}
    }
}
static DWORD WINAPI render(void *unused){
    (void)unused;read_assets();
    HWAVEOUT device=NULL;WAVEFORMATEX format={WAVE_FORMAT_PCM,2,RATE,RATE*4,4,16,0};
    WAVEHDR hdr[BUFFERS]={0};int16_t pcm[BUFFERS][BLOCK*2];unsigned prepared=0;
    if(!loaded_count||waveOutOpen(&device,WAVE_MAPPER,&format,0,0,CALLBACK_NULL)!=MMSYSERR_NOERROR)goto fail;
    for(unsigned i=0;i<BUFFERS;i++){
        hdr[i].lpData=(LPSTR)pcm[i];hdr[i].dwBufferLength=sizeof pcm[i];
        if(waveOutPrepareHeader(device,&hdr[i],sizeof(WAVEHDR))!=MMSYSERR_NOERROR)goto fail;
        ++prepared;
    }
    InterlockedExchange(&audio_state,1);
    mixer m={0};int playing=0;
    while(WaitForSingleObject(quit,8)==WAIT_TIMEOUT){
        request batch[QUEUE_COUNT];unsigned count;int stop;
        EnterCriticalSection(&lock);
        stop=stop_requested||GetTickCount64()>=keep_until; stop_requested=0;
        count=stop?0:queued;memcpy(batch,queue,count*sizeof(request));queued=0;
        LeaveCriticalSection(&lock);
        if(stop&&playing){waveOutReset(device);memset(&m,0,sizeof m);playing=0;}
        for(unsigned i=0;i<count;i++)play(&m,batch[i]);
        for(unsigned i=0;i<BUFFERS;i++){
            if(!active(&m))break;
            if(hdr[i].dwFlags&WHDR_INQUEUE)continue;
            mix(&m,pcm[i],BLOCK);
            if(waveOutWrite(device,&hdr[i],sizeof(WAVEHDR))!=MMSYSERR_NOERROR)goto fail;
            playing=1;
        }
    }
    goto done;
fail:
    InterlockedExchange(&audio_state,-1);
done:
    if(device){waveOutReset(device);for(unsigned i=0;i<prepared;i++)waveOutUnprepareHeader(device,&hdr[i],sizeof(WAVEHDR));waveOutClose(device);}
    for(unsigned i=0;i<CLIP_COUNT;i++){free(clips[i].data);clips[i]=(clip){0};}
    return 0;
}
static void VISE_CALL on_tick(void *u,double dt){
    (void)u;(void)dt;LONG state=InterlockedCompareExchange(&audio_state,0,0);
    if(!state||state==reported)return;reported=state;
    char msg[128];
    if(state==1)snprintf(msg,sizeof msg,"FieldKit Audio: ready (%ld/%d clips, Windows stereo mixer)",(long)loaded_count,CLIP_COUNT);
    else snprintf(msg,sizeof msg,"FieldKit Audio: no playable output/asset initialization failed; Outbreak continues silently");
    api->log(api->ctx,state==1?VISE_LOG_INFO:VISE_LOG_WARN,sv(msg));
}
static void release(void){
    if(api){
        if(vise_handle_valid(event_id))api->unsubscribe_event(api->ctx,event_id);
        if(vise_handle_valid(tick_id))api->unregister_tick(api->ctx,tick_id);
    }
    event_id=tick_id=(vise_handle_t){0};
    if(quit)SetEvent(quit);
    if(worker){WaitForSingleObject(worker,INFINITE);CloseHandle(worker);worker=NULL;}
    if(quit){CloseHandle(quit);quit=NULL;}
    if(locked){DeleteCriticalSection(&lock);locked=0;}
    api=NULL;
}
VISE_PLUGIN_ENTRY(const vise_host_api_v1 *host,vise_plugin_info_v1 *info){
    if(!host||!info||host->abi_major!=1||host->abi_minor<3||host->size<offsetof(vise_host_api_v1,emit_event)+sizeof(host->emit_event))return VISE_ERR_ABI_MISMATCH;
    if(!host->subscribe_event||!host->unsubscribe_event||!host->register_tick||!host->unregister_tick||!host->log)return VISE_ERR_NOT_SUPPORTED;
    if(api)return VISE_ERR_ALREADY_REGISTERED;
    api=host;queued=0;stop_requested=1;keep_until=0;audio_state=0;loaded_count=0;reported=0;
    InitializeCriticalSection(&lock);locked=1;quit=CreateEventW(NULL,TRUE,FALSE,NULL);
    if(!quit||!(worker=CreateThread(NULL,0,render,NULL,0,NULL))||
       host->subscribe_event(host->ctx,sv("fieldkit.audio"),on_event,NULL,&event_id)!=VISE_OK||
       host->register_tick(host->ctx,on_tick,NULL,&tick_id)!=VISE_OK){release();return VISE_ERR_UNAVAILABLE;}
    *info=(vise_plugin_info_v1){sizeof(*info),1,3,sv("FieldKit Audio"),sv("0.9.6"),sv("FieldKit")};
    return VISE_OK;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1 *host){if(host==api)release();}
#endif
