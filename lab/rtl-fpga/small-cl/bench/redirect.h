/* Forced (gcc -include) into the files of the host program that talk to the system, by tests/cl_build.py: these calls go to cl_bench.cpp, whose time is the
 * cycles of the simulation. Everything else is what runs on the real machine. BENCH_DMA: only for aws.c. */
#ifndef SMALL_CL_REDIRECT_H
#define SMALL_CL_REDIRECT_H
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <sys/types.h>
#include <sys/vfs.h>
#include <time.h>
#include <unistd.h>
int bench_fstatfs(int fd, struct statfs *fs);
int bench_clock_gettime(clockid_t clock, struct timespec *t);
int bench_clock_nanosleep(clockid_t clock, int flags, const struct timespec *t, struct timespec *left);
ssize_t bench_pread(int fd, void *data, size_t n, off_t address);
ssize_t bench_pwrite(int fd, const void *data, size_t n, off_t address);
int bench_close(int fd);
void bench_pause(void);
#define fstatfs bench_fstatfs
#define clock_gettime bench_clock_gettime
#define clock_nanosleep bench_clock_nanosleep
#ifdef BENCH_DMA
#define pread bench_pread
#define pwrite bench_pwrite
#define close bench_close
#define __builtin_ia32_pause bench_pause
#endif
#endif
