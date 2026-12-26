// Shared DirectShow playback state machine, tested with an in-memory graph.
static int update(track *t,order o,double dt){
 long code;LONG_PTR a,b;
 while(IMediaEvent_GetEvent(t->events,&code,&a,&b,0)==S_OK){
  IMediaEvent_FreeEventParams(t->events,code,a,b);
  if(code==EC_ERRORABORT||code==EC_USERABORT)return 0;
  if(code==EC_COMPLETE){t->ended=1;t->running=0;}
 }
 if(t->ended){
  if(!o.loop||o.state!=1)return 1;
  LONGLONG start=0;
  if(FAILED(IMediaSeeking_SetPositions(t->seek,&start,AM_SEEKING_AbsolutePositioning,NULL,AM_SEEKING_NoPositioning)))return 0;
  t->ended=0;t->level=0;
 }
 int play=o.state==1;
 t->level=fade(t->level,play,o,dt);
 double level=t->level;LONGLONG pos=0;
 if(o.loop&&SUCCEEDED(IMediaSeeking_GetCurrentPosition(t->seek,&pos))&&t->duration>10000000)
    level=fmin(level,fmax(0,(t->duration-pos)/1800000.0));
 long db=gain(level*o.volume/100.0);
 if(t->db!=db){if(FAILED(IBasicAudio_put_Volume(t->audio,db)))return 0;t->db=db;}
 if(play&&!t->running){if(FAILED(IMediaControl_Run(t->control)))return 0;t->running=1;}
 if(!play&&t->running&&t->level==0){if(FAILED(IMediaControl_Pause(t->control)))return 0;t->running=0;}
 return 1;
}
