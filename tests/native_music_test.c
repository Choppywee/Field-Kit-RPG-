#include "../native/fieldkit_music.c"
#include <assert.h>
typedef long long LONGLONG,LONG_PTR;
typedef struct {int running,ended;double level;long db;LONGLONG duration;} track;
static LONGLONG position;
static int signal_code,runs,pauses,seeks;
static int event(long *code){if(!signal_code)return 1;*code=signal_code;signal_code=0;return 0;}
#define IMediaEvent_GetEvent(e,c,a,b,d) ((void)a,(void)b,event(c))
#define IMediaEvent_FreeEventParams(e,c,a,b) ((void)0)
#define S_OK 0
#define FAILED(x) ((x)<0)
#define SUCCEEDED(x) ((x)>=0)
#define EC_ERRORABORT 1
#define EC_USERABORT 2
#define EC_COMPLETE 3
#define IMediaSeeking_SetPositions(s,p,a,b,c) (position=*(p),++seeks)
#define IMediaSeeking_GetCurrentPosition(s,p) (*(p)=position,0)
#define IBasicAudio_put_Volume(a,b) 0
#define IMediaControl_Run(c) (++runs)
#define IMediaControl_Pause(c) (++pauses)
#include "../native/music_update.h"
static void simulate(void){
 track t={.duration=2300000000LL};
 order o={1,1,1,40,20,15};
 for(int i=0;i<90;i++)assert(update(&t,o,.025));
 assert(runs==1&&t.running&&t.db==-795);
 position=113300000;o.state=2;
 for(int i=0;i<70;i++)assert(update(&t,o,.025));
 assert(pauses==1&&!t.running&&t.db==-10000);
 o.state=1;assert(update(&t,o,.025)&&runs==2&&position==113300000&&seeks==0);
 signal_code=EC_COMPLETE;assert(update(&t,o,.025)&&seeks==1&&position==0&&runs==3);
 signal_code=EC_COMPLETE;o.loop=0;
 assert(update(&t,o,.025)&&t.ended&&runs==3);
 signal_code=EC_ERRORABORT;assert(!update(&t,o,.025));
 assert(!mp3(NULL));
 FILE *f=tmpfile();assert(f);fputs("invalid mp3 track",f);rewind(f);assert(!mp3(f));fclose(f);
 f=fopen("plugins/fieldkit-soundtrack/01.mp3","rb");if(f){assert(mp3(f));fclose(f);}
 puts("PASS simulated DirectShow single run, pause position, loop, end, decode error and MP3 header checks");
}
static int decode(const char *s,order *o){return parse((vise_str_view_t){s,strlen(s)},o);}
int main(void){
 simulate();
 order o;
 assert(!decode("{\"data\":\"1,21,1,40,20,15\"}",&o));
 assert(!decode("{\"data\":\"1,2,1,101,20,15\"}",&o));
 assert(!decode("{\"data\":\"1,2,1,40,20,15x\"}",&o));
 assert(decode("{ \"data\" : \"1,1,1,40,20,15\"}",&o));
 double x=0;
 for(int i=0;i<40;i++)x=fade(x,1,o,.025);
 assert(fabs(x-.5)<1e-6);
 for(int i=0;i<41;i++)x=fade(x,1,o,.025);
 assert(x==1&&gain(x)==0&&gain(.40)==-795);
 for(int i=0;i<60;i++)x=fade(x,0,o,.025);
 assert(x<1e-6&&gain(x)==-10000);
 o.in=o.out=0;assert(fade(0,1,o,.01)==1&&fade(1,0,o,.01)==0);
 puts("PASS native music command validation and linear amplitude ramps");
}
