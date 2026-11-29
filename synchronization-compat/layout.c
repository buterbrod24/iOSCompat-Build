#include <stdint.h>
#include <stddef.h>
typedef struct { uint64_t size,stride; uint32_t flags,extra; } Layout;
_Static_assert(sizeof(Layout)==24,"record size");
int raw_layout(const Layout *in, int64_t count, uint32_t raw, Layout *out) {
 if (!in || !out || raw>15 || in->size>in->stride || in->extra>0x7fffffffU) return 1;
 uint32_t a=(in->flags&255U)+1;
 if ((a&(a-1)) || in->stride%a) return 1;
 Layout r=*in;
 if(raw&1){uint64_t n=count>0?(uint64_t)count:0; if(n && r.stride>UINT64_MAX/n)return 2; r.size=r.stride=r.stride*n;}
 r.flags=(in->flags&255U)|0x800000U;
 if((raw&2)&&(in->flags&0x100000U))r.flags|=0x100000U;
 if(!(raw&4))r.flags|=0x1000000U;
 if(raw&8)r.flags|=0x10000U;
 if(r.size>3 || (in->flags&0x20000U))r.flags|=0x20000U;
 *out=r; return 0;
}
