## lock-obj-pub.ubicom32-unknown-linux-gnu.h
## Values from uClibc-ng (LinuxThreads) on ubicom32:
## sizeof(pthread_mutex_t) = 24, alignment 4, initializer all zero.
## To be included by mkheader into gpg-error.h

typedef struct
{
  long _vers;
  union {
    volatile char _priv[24];
    long _x_align;
    long *_xp_align;
  } u;
} gpgrt_lock_t;

#define GPGRT_LOCK_INITIALIZER {1,{{0,0,0,0,0,0,0,0, \
                                    0,0,0,0,0,0,0,0, \
                                    0,0,0,0,0,0,0,0}}}
##
## Local Variables:
## mode: c
## buffer-read-only: t
## End:
##
