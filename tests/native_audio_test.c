#include <assert.h>
#include "../native/fieldkit_audio.c"
static vise_str_view_t v(const char *s){return (vise_str_view_t){s,strlen(s)};}
int main(void){
    request r={0};
    assert(parse(v("{\"data\":\"keep\"}"),&r)==2);
    assert(parse(v("{ \"data\" : \"stop\" }"),&r)==3);
    assert(parse(v("{\"data\":\"09020070\"}"),&r)==1&&r.id==9&&r.left==20&&r.right==70);
    assert(!parse(v("{\"data\":\"15020070\"}"),&r));
    assert(!parse(v("{\"data\":\"09101070\"}"),&r));
    assert(!parse(v("{\"data\":\"09000000\"}"),&r));
    assert(!parse(v("{\"data\":\"09020070\",\"x\":1}"),&r));
    assert(!parse(v("{\"data\":\"0a020070\"}"),&r));
    for(unsigned i=0;i<CLIP_COUNT;i++){
        char path[128];snprintf(path,sizeof path,"plugins/fieldkit-audio/%02u.wav",i);
        FILE *f=fopen(path,"rb");assert(f);
        assert(load_wav(f,&clips[i])&&clips[i].frames>RATE/2);fclose(f);
        free(clips[i].data);clips[i]=(clip){0};
    }
    int16_t samples[]={20000,-20000,10000};
    for(unsigned i=0;i<CLIP_COUNT;i++)clips[i]=(clip){samples,3};
    mixer m={0};int16_t stereo[8]={0};
    play(&m,(request){1,25,75});mix(&m,stereo,4);
    assert(stereo[0]==5000&&stereo[1]==15000&&stereo[2]==-5000&&stereo[3]==-15000&&stereo[6]==0&&!active(&m));
    for(int i=0;i<VOICE_COUNT;i++)play(&m,(request){1,100,100});
    play(&m,(request){2,100,100});assert(m.voices[0].id==1);
    play(&m,(request){7,100,100});assert(m.voices[0].id==7);
    mix(&m,stereo,3);assert(stereo[0]==32767&&stereo[2]==-32768&&!active(&m));
    puts("PASS native audio: all 15 supplied PCM clips decode, strict command validation, stereo gains, four voice cap, death priority, saturation and end of playback");
}
