/* The part of exchange_platform.c that only real huge pages can prove: real hugetlbfs, real fpga_dma_mem.c of AWS, real NUMA calls. The
 * FPGAs are the fake ones of fake_sdk.c. Launched by huge_pages.sh, which prepares the machine.
 *   huge_pages_test <work directory> <ring directory> killed       an FPGA program is killed, the next one finds the same memory
 *   huge_pages_test <work directory> <ring directory> fails <words>   xs_open must say these words, and leave nothing behind */
#include "../host/exchange_platform.h"
#include "fake_sdk.h"

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>

static int bad;
#define CHECK(x) do { if (!(x)) { printf("  FAILED line %d: %s\n", __LINE__, #x); bad++; } } while (0)
static struct xs_machine m;

static long free_pages(void) {
  long n = -1;
  FILE *f = fopen("/sys/kernel/mm/hugepages/hugepages-2048kB/free_hugepages", "r");
  if (!f || fscanf(f, "%ld", &n) != 1) exit(2);
  fclose(f);
  return n;
}
static uint8_t pattern(int file, size_t i) { return (uint8_t)(i * 31 + i / 4096 * 7 + (size_t)file * 101 + 1); }

static void killed(const struct xs_config *c) {
  static const int file[] = {0, 1, 8};
  uint64_t *pa = mmap(NULL, 4096, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANONYMOUS, -1, 0);
  long before = free_pages();
  pid_t pid = fork();
  if (pid == 0) {
    if (xs_open(&m, c)) { printf("  %s\n", m.error); fflush(stdout); _exit(1); }
    for (int k = 0; k < 3; k++) {
      pa[file[k]] = m.host.phys[file[k]];
      for (size_t i = 0; i < XS_PAGE; i++) m.host.virt[file[k]][i] = pattern(file[k], i);
    }
    m.host.p.write(m.host.p.ctx, 1, FNXS_R_COMMAND, 1);        /* on, and nobody turns it off */
    kill(getpid(), SIGKILL);
  }
  int status;
  waitpid(pid, &status, 0);
  CHECK(WIFSIGNALED(status) && WTERMSIG(status) == SIGKILL);
  CHECK(fake->fpga[1].on);
  CHECK(before - free_pages() == 3);                           /* the pages still belong to the files: nobody else can get them */
  /* a program that takes every page left */
  size_t rest = (size_t)free_pages() * XS_PAGE;
  uint8_t *hog = mmap(NULL, rest, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_HUGETLB, -1, 0);
  CHECK(hog != MAP_FAILED);
  if (hog != MAP_FAILED) { memset(hog, 0xFF, rest); CHECK(free_pages() == 0); munmap(hog, rest); }
  fake->bars_open = 0;
  if (xs_open(&m, c)) { printf("  FAILED: %s\n", m.error); bad++; return; }
  CHECK(!fake->fpga[1].on);
  for (int k = 0; k < 3; k++) {
    int f = file[k];
    size_t wrong = 0;
    CHECK(m.host.phys[f] != 0 && m.host.phys[f] % XS_PAGE == 0);
    CHECK(m.host.phys[f] == pa[f]);                             /* the same physical page */
    for (size_t i = 4; i < XS_PAGE; i++) wrong += m.host.virt[f][i] != pattern(f, i);
    CHECK(wrong == 0);
    CHECK(*(uint32_t *)(void *)m.host.virt[f] == 0);            /* fact 1 of the plan: the SDK writes 4 bytes. That is why the FPGAs go off first */
    CHECK(m.node[f] >= 0);
    printf("  ring %d: physical 0x%llx, node %d\n", f, (unsigned long long)m.host.phys[f], m.node[f]);
  }
  CHECK(m.host.phys[0] != m.host.phys[1] && m.host.phys[1] != m.host.phys[8] && m.host.phys[0] != m.host.phys[8]);
  CHECK(fnxs_turn_on(&m.host) == 0);
  CHECK(xs_close(&m) == 0);
  CHECK(before - free_pages() == 3);                           /* closing keeps the files too */
}

int main(int argc, char **argv) {
  char dir[300], lock[400];
  if (argc < 4) return 2;
  snprintf(dir, sizeof dir, "%s/machine-%d", argv[1], (int)getpid());
  if (mkdir(dir, 0700)) { perror(dir); return 2; }
  snprintf(lock, sizeof lock, "%s/lock", dir);
  fake_new(2, dir);
  struct xs_config c = {.fpgas = 2, .ring_dir = argv[2], .lock_path = lock, .pci_dir = fake->root};
  if (!strcmp(argv[3], "killed")) killed(&c);
  else {
    long before = free_pages();
    CHECK(xs_open(&m, &c) == -1);
    printf("  said: %s\n", m.error);
    CHECK(argc == 5 && strstr(m.error, argv[4]));
    CHECK(before - free_pages() <= 1 && fake->bars_open == 0);  /* a ring file made before the error stays: they are never deleted */
  }
  return bad != 0;
}
