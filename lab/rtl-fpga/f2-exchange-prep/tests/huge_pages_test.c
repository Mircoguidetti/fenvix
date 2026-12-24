/* The part of mixed_platform.c that only real huge pages can prove: real hugetlbfs, real fpga_dma_mem.c of AWS. The listed FPGA is the fake one
 * of exchange-shell/tests/fake_sdk.c. Launched by huge_pages.sh, which prepares the machine; same shape as exchange-shell/tests/huge_pages_test.c.
 *   huge_pages_test <work directory> <ring directory> killed          a program with 7 fakes is killed, the next one finds the same 9 pages; then it exchanges
 *   huge_pages_test <work directory> <ring directory> fails <words>   mx_open must say these words, and leave nothing behind */
#include "fake_sdk.h"
#include "mixed_platform.h"

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>

static int bad;
#define CHECK(x) do { if (!(x)) { printf("  FAILED line %d: %s\n", __LINE__, #x); bad++; } } while (0)
enum { ALL = 8, REAL = 3 };
static struct mx_machine m;

static long free_pages(void) {
  long n = -1;
  FILE *f = fopen("/sys/kernel/mm/hugepages/hugepages-2048kB/free_hugepages", "r");
  if (!f || fscanf(f, "%ld", &n) != 1) exit(2);
  fclose(f);
  return n;
}
static uint8_t pattern(int reader, size_t i) { return (uint8_t)(i * 31 + i / 4096 * 7 + (size_t)reader * 101 + 1); }

/* fake -> fake and fake -> host, through the physical addresses that the program has written in the registers */
static void exchange(void) {
  static struct fnxs_lot l;
  static uint8_t d[4 * 64];
  uint16_t number = 0;
  CHECK(fnxs_turn_on(&m.host) == 0);
  for (size_t i = 0; i < sizeof d; i++) d[i] = pattern(20, i);
  for (int s = 0; s < ALL; s++) for (int to = 0; to <= FNXS_HOST; to++) {
    if (s == REAL || to == REAL || to == s) continue;
    CHECK(peers_send(&m.peers, s, to, (uint16_t)(s * 10 + to), 5, 6, 4, d) == 1);
    peers_flush(&m.peers, s);
    CHECK((to == FNXS_HOST ? fnxs_receive(&m.host, s, &l) : peers_receive(&m.peers, to, s, &l)) == 1);
    CHECK(l.lot == s * 10 + to && l.run == 5 && l.k == 6 && memcmp(l.d, d, sizeof d) == 0);
    if (to == FNXS_HOST) continue;
    peers_give_back(&m.peers, to, s, 77);
    peers_flush(&m.peers, to);
    CHECK(peers_receive(&m.peers, s, to, &l) == 0);            /* a message with the credit and no lot */
    CHECK(peers_take_credit(&m.peers, s, to, &number) == 1 && number == 77);
  }
}

static void killed(const struct mx_config *c) {
  uint64_t *pa = mmap(NULL, 4096, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANONYMOUS, -1, 0);
  long before = free_pages();
  pid_t pid = fork();
  if (pid == 0) {
    if (mx_open(&m, c)) { printf("  %s\n", m.error); fflush(stdout); _exit(1); }
    for (int k = 0; k <= FNXS_HOST; k++) {
      pa[k] = m.host.phys[k];
      for (size_t i = 0; i < XS_PAGE; i++) m.host.virt[k][i] = pattern(k, i);
    }
    m.host.p.write(m.host.p.ctx, REAL, FNXS_R_COMMAND, 1);     /* on, and nobody turns it off */
    kill(getpid(), SIGKILL);
  }
  int status;
  waitpid(pid, &status, 0);
  CHECK(WIFSIGNALED(status) && WTERMSIG(status) == SIGKILL);
  CHECK(fake->fpga[0].on);
  CHECK(before - free_pages() == 9);                           /* the pages still belong to the files: nobody else can get them */
  size_t rest = (size_t)free_pages() * XS_PAGE;                /* a program that takes every page left */
  uint8_t *hog = mmap(NULL, rest, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_HUGETLB, -1, 0);
  CHECK(hog != MAP_FAILED);
  if (hog != MAP_FAILED) { memset(hog, 0xFF, rest); CHECK(free_pages() == 0); munmap(hog, rest); }
  fake->bars_open = 0;
  if (mx_open(&m, c)) { printf("  FAILED: %s\n", m.error); bad++; return; }
  CHECK(!fake->fpga[0].on);
  for (int k = 0; k <= FNXS_HOST; k++) {
    size_t wrong = 0;
    CHECK(m.host.phys[k] != 0 && m.host.phys[k] % XS_PAGE == 0 && m.host.phys[k] == pa[k]);
    for (int j = 0; j < k; j++) CHECK(m.host.phys[j] != m.host.phys[k]);
    for (size_t i = 4096; i < XS_PAGE; i++) wrong += m.host.virt[k][i] != pattern(k, i);         /* mapping writes in the first bytes, no more */
    if (wrong) { printf("  FAILED: page of %d, %zu bytes changed\n", k, wrong); bad++; }
  }
  exchange();
  CHECK(mx_close(&m) == 0 && !fake->fpga[0].on);
  CHECK(before - free_pages() == 9);
}

static void fails(const struct mx_config *c, const char *words) {
  CHECK(mx_open(&m, c) == -1);
  printf("  %s\n", m.error);
  CHECK(strstr(m.error, words) != NULL);
  for (int k = 0; k <= FNXS_HOST; k++) CHECK(!m.host.virt[k]);
  CHECK(fake->bars_open == 0);
}

int main(int argc, char **argv) {
  char lock[500];
  if (argc < 4) return 2;
  fake_new(1, argv[1]);
  snprintf(lock, sizeof lock, "%s/lock", argv[1]);
  struct mx_config c = {.participants = ALL, .real = REAL, .xs = {.ring_dir = argv[2], .lock_path = lock, .pci_dir = fake->root}};
  if (!strcmp(argv[3], "killed")) killed(&c);
  else if (argc > 4) fails(&c, argv[4]);
  else return 2;
  return bad != 0;
}
