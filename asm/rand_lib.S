#ifndef __GUARD_RAND_LIB_S__
#define __GUARD_RAND_LIB_S__ 0

#define __RAND8__ (((__COUNTER__ + (3*__COUNTER__ + 7*__COUNTER__ + 13*__COUNTER__ + 19*__COUNTER__) ^ (5*__COUNTER__ + 11*__COUNTER__ + 7*__COUNTER__ + 23*__COUNTER__))>>3) & 0xFF)
#define __RAND16__ (__RAND8__ | (__RAND8__ << 8))
#define __RAND32__ (__RAND16__ | (__RAND16__ << 16))
#define __RAND64__ (__RAND32__ | (__RAND32__ << 32))
#define __RANDOM__ __RAND32__

#endif
