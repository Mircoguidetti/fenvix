/* Forced into exchange_platform.c (gcc -include) by cores.py: these three calls go to cores_sdk.h, which counts clock cycles. */
#define _GNU_SOURCE
#include <sys/vfs.h>
#include <time.h>
int bench_fstatfs(int fd, struct statfs *fs);
int bench_clock_gettime(clockid_t clock, struct timespec *t);
int bench_clock_nanosleep(clockid_t clock, int flags, const struct timespec *t, struct timespec *left);
#define fstatfs bench_fstatfs
#define clock_gettime bench_clock_gettime
#define clock_nanosleep bench_clock_nanosleep
