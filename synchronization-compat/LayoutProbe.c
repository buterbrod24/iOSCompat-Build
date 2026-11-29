#include "LayoutProbe.h"
#include <stddef.h>
typedef struct { uint64_t size,stride; uint32_t flags,extra; } Layout;
extern int raw_layout(const Layout *, int64_t, uint32_t, Layout *);
uint32_t layout_probe(void) {
 uint32_t pass=0;
 Layout x={8,8,7,9}, y={99,99,99,99};
 if(raw_layout(&x,INT64_MAX,1,&y)==2 && y.size==99 && y.stride==99 && y.flags==99 && y.extra==99) pass|=1u;
 if(raw_layout(&x,INT64_MIN,1,&y)==0 && y.size==0 && y.stride==0 && y.extra==9) pass|=2u;
 if(raw_layout(&x,0,16,&y)==1) pass|=4u;
 if(raw_layout(NULL,0,0,&y)==1) pass|=8u;
 if(raw_layout(&x,0,0,NULL)==1) pass|=16u;
 if(raw_layout(&x,0,0,&x)==0 && x.size==8 && x.stride==8 && x.flags==0x1820007 && x.extra==9) pass|=32u;
 Layout bad={8,8,2,0}; if(raw_layout(&bad,0,0,&y)==1) pass|=64u;
 return pass;
}
