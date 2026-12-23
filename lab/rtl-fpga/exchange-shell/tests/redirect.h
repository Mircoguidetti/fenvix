/* Forced into every file of the host test (gcc -include): the few system calls that a machine without FPGAs, huge pages and a second
 * NUMA node cannot serve go through fake_sdk.c. The sources under test are not changed. */
#ifndef REDIRECT_H
#define REDIRECT_H
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <dirent.h>
#include <fcntl.h>
#include <stdio.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/vfs.h>
#include <time.h>
#include <unistd.h>
FILE *fake_fopen(const char *path, const char *mode);
DIR *fake_opendir(const char *path);
int fake_open(const char *path, int flags, ...);
int fake_stat(const char *path, struct stat *st);
int fake_fstatfs(int fd, struct statfs *fs);
ssize_t fake_pwrite(int fd, const void *data, size_t n, off_t at);
int fake_clock_nanosleep(clockid_t clock, int flags, const struct timespec *t, struct timespec *left);
long fake_syscall(long number, ...);
#ifndef FAKE_SDK_C
#define fopen(p, m) fake_fopen(p, m)
#define opendir(p) fake_opendir(p)
#define open(...) fake_open(__VA_ARGS__)
#define stat(p, s) fake_stat(p, s)
#define pwrite(f, d, n, a) fake_pwrite(f, d, n, a)
#ifndef REAL_MEMORY                         /* huge_pages.sh: only the FPGAs are fake */
#define fstatfs(f, s) fake_fstatfs(f, s)
#define clock_nanosleep(c, f, t, l) fake_clock_nanosleep(c, f, t, l)
#define syscall(...) fake_syscall(__VA_ARGS__)
#endif
#endif
#endif
