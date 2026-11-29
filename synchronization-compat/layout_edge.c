#include <assert.h>
#include <stdio.h>
#include "layout.c"
int main(void){
 Layout x={8,8,7,9}, y={99,99,99,99};
 assert(raw_layout(&x,INT64_MAX,1,&y)==2 && y.size==99 && y.stride==99 && y.flags==99 && y.extra==99);
 assert(raw_layout(&x,INT64_MIN,1,&y)==0 && y.size==0 && y.stride==0 && y.extra==9);
 assert(raw_layout(&x,0,16,&y)==1);
 assert(raw_layout(NULL,0,0,&y)==1);
 assert(raw_layout(&x,0,0,NULL)==1);
 assert(raw_layout(&x,0,0,&x)==0 && x.size==8 && x.stride==8 && x.flags==0x1820007 && x.extra==9);
 Layout bad={8,8,2,0}; assert(raw_layout(&bad,0,0,&y)==1);
 puts("7/7 PASS"); return 0;
}
