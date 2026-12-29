#include "../native/fieldkit_view.c"
#include <assert.h>
#include <string.h>
int main(void){
 char a[]="{\"rows\":[{\"id\":\"camera/freecam\",\"label\":\"Freecam\",\"value\":true},{\"id\":\"camera/view\",\"label\":\"First-Person View\",\"value\":false}]}";
 char b[512];strcpy(b,a);
 assert(row(b,1)==2 && !strcmp(cmd,"{\"cmd\":\"toggle\",\"row_id\":\"camera/view\",\"value\":true}\n"));
 strcpy(b,a);assert(row(b,0)==0);
 strcpy(b,"{\"rows\":[{\"id\":19,\"label\":\"First-Person View\",\"value\":true}]}");
 assert(row(b,0)==2&&strstr(cmd,"\"row_id\":19,\"value\":false"));
 strcpy(b,"{\"rows\":[{\"id\":5,\"label\":\"First-Person in Vehicles\",\"value\":true}]}");assert(row(b,0)==-1);
 strcpy(b,"{\"rows\":[{\"id\":\"invalid value\",\"label\":\"First-Person View\",\"value\":true}]}");assert(row(b,0)==-1);
 return 0;
}
