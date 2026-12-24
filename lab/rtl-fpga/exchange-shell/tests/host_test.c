/* The host part alone, on a fake machine (fake_sdk.h). Every step of xs_open, every error, a program killed half way.
 *   host_test <empty directory> [case name]      prints one line per case; exit code 1 if one fails */
#include "../host/exchange_platform.h"
#include "fake_sdk.h"

#include <dirent.h>
#include <fpga_mgmt.h>
#include <linux/mempolicy.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>

static char base[200], dir[300], rings[400], lock[400];
static int bad, bad_here;
static struct xs_machine m;

#define CHECK(x) do { if (!(x)) { printf("  FAILED %s:%d: %s   [error: %s] [log: %s]\n", __func__, __LINE__, #x, m.error, fake->log); bad_here++; } } while (0)
static struct xs_config config(int fpgas) { return (struct xs_config){.fpgas = fpgas, .ring_dir = rings, .lock_path = lock, .pci_dir = fake->root}; }
static int opens(struct xs_config c) { fake->log[0] = 0; return xs_open(&m, &c); }
static int files_before;                                       /* files open in this program, counted by the kernel */
static int open_files(void) {
  int n = 0;
  DIR *d = opendir("/proc/self/fd");
  if (!d) exit(2);
  while (readdir(d)) n++;
  closedir(d);
  return n;
}
/* closed after a -1: nothing left open, nothing left mapped, and the lock is free */
static void check_released(void) {
  CHECK(fake->bars_open == 0);
  CHECK(open_files() == files_before);
  CHECK(m.lock_fd == -1);
  for (int i = 0; i < 9; i++) CHECK(m.ring_fd[i] == -1 && m.va[i] == 0 && !m.host.vir[i]);
  CHECK(fnxs_accendi(&m.host) == -1);
}
static void expect_error(struct xs_config c, const char *words) {
  CHECK(opens(c) == -1);
  CHECK(strstr(m.error, words) != NULL);
  check_released();
}
static const char *at(const char *word) { const char *p = strstr(fake->log, word); return p ? p : fake->log + strlen(fake->log); }

static void normal(void) {
  fake_new(3, dir);
  CHECK(opens(config(3)) == 0);
  CHECK(m.host.n == 3 && m.host.tutte == 3 && m.host.a == 11);
  for (int i = 0; i < 3; i++) {
    CHECK(m.slot[i] == i);
    CHECK(fake_command(i) == (0x0140 | 6));                    /* memory and bus master on, the other bits as they were */
    CHECK(m.host.fis[i] == 0x4000000000ull + ((uint64_t)(8 - i) << 22));
  }
  CHECK(m.host.fis[8] == 0x4000000000ull);
  CHECK(m.host.vir[3] == NULL && m.host.vir[8] != NULL);
  for (int i = 0; i < 9; i++) if (m.host.vir[i]) memset(m.host.vir[i], 0x5A, XS_PAGE);              /* every byte is ours */
  CHECK(fnxs_accendi(&m.host) == 0);
  for (int i = 0; i < 3; i++) {
    CHECK(fake->fpga[i].on);
    CHECK(fake->fpga[i].reg[8] == (uint32_t)(m.host.fis[i] + (1 << 20)) && fake->fpga[i].reg[9] == 0x40);
  }
  CHECK(xs_close(&m) == 0);
  for (int i = 0; i < 3; i++) CHECK(!fake->fpga[i].on);
  CHECK(fake->unmapped_files == 4);
  check_released();
}
static void order(void) {                                      /* the memory bit, then the first read; every FPGA off, then the files, then the bus masters */
  fake_new(2, dir);
  CHECK(opens(config(2)) == 0);
  CHECK(at("command:42") < at("id:0"));
  CHECK(at("off:0") < at("map:0") && at("off:1") < at("map:0"));
  CHECK(at("map:0") < at("map:1") && at("map:1") < at("map:8") && at("map:8") < at("command:46"));
  CHECK(strstr(fake->log, "off:0 id:0") != NULL);              /* a read right after the command, to push it in */
  fake->log[0] = 0;
  CHECK(fnxs_accendi(&m.host) == 0);
  CHECK(strstr(fake->log, "on:0 id:0") != NULL);
  xs_close(&m);
}
static void fewer_rings(void) {                                /* a = 9: same files, smaller rings */
  struct xs_config c;
  fake_new(1, dir);
  c = config(1);
  c.a = 9;
  CHECK(opens(c) == 0 && m.host.a == 9);
  CHECK(fnxs_accendi(&m.host) == 0);
  xs_close(&m);
}
static void bad_configuration(void) {
  struct { int fpgas, a; } v[] = {{0, 0}, {9, 0}, {-1, 0}, {1, 8}, {1, 12}, {1, -1}};
  fake_new(1, dir);
  for (unsigned i = 0; i < sizeof v / sizeof *v; i++) {
    struct xs_config c = config(v[i].fpgas);
    c.a = v[i].a;
    expect_error(c, "bad configuration");
    CHECK(fake->describes == 0);
  }
}
static void skipped_slots(void) {                              /* cleared, and an AFI without the exchange: not in the list, not touched */
  fake_new(4, dir);
  fake->fpga[0].status = FPGA_STATUS_CLEARED;
  fake->fpga[2].afi = AFI_OTHER;
  fake->fpga[2].reg[0] = 0x464E5833u;                          /* "FNX3", the CL of phase 3 */
  CHECK(opens(config(2)) == 0);
  CHECK(m.host.tutte == 2 && m.slot[0] == 1 && m.slot[1] == 3);
  CHECK(fake_command(0) == 0x0140);
  CHECK(fake->describe_of_empty == 0);
  CHECK(fake->bars_open == 2);
  char path[500];                                              /* the files follow the slot, not the place in the list */
  for (int i = 0; i < 4; i++) { snprintf(path, sizeof path, "%s/ring-%d", rings, i); CHECK((access(path, F_OK) == 0) == (i == 1 || i == 3)); }
  xs_close(&m);
}
static void every_bad_state(void) {
  struct { int status; const char *name; } v[] = {{FPGA_STATUS_BUSY, "busy"}, {FPGA_STATUS_NOT_PROGRAMMED, "not-programmed"},
    {FPGA_STATUS_CACHING_AFI, "afi-cache-in-progress"}, {FPGA_STATUS_LOADING_RL, "rl-reload"}, {FPGA_STATUS_LOAD_FAILED, "load-failed"}, {6, "internal-error"}};
  for (unsigned i = 0; i < sizeof v / sizeof *v; i++) {
    fake_new(2, dir);
    fake->fpga[1].status = v[i].status;
    expect_error(config(1), v[i].name);                        /* even if this program does not use it */
    CHECK(strstr(m.error, "slot 1") != NULL);
    CHECK(!strstr(fake->log, "map") && !strstr(fake->log, "off"));
  }
}
static void unreadable(void) {
  fake_new(2, dir);
  fake->fpga[1].afi = AFI_MUTE;
  expect_error(config(1), "slot 1 does not answer on BAR0");
  fake->fpga[1].afi = AFI_EXCHANGE;
  fake->peek_errors = 1;
  expect_error(config(1), "slot 0 does not answer on BAR0");
  fake->fpga[1].describe_error = -110;
  expect_error(config(1), "slot 1: cannot read its state: error -110");
  CHECK(!strstr(fake->log, "map"));
}
static void lost_devices(void) {                               /* the real fpga_pci_sysfs.c says who is there */
  fake_new(3, dir);
  fake_remove(1, 0);
  expect_error(config(1), "cannot list the FPGAs");            /* there, and cannot be read: never skipped */
  CHECK(!strstr(fake->log, "map"));
  fake_new(0, dir);
  expect_error(config(1), "cannot list the FPGAs");
  fake_new(3, dir);
  fake_remove(2, 1);                                           /* gone altogether: only the caller can know */
  fake->n = 2;
  struct xs_config c = config(2);
  CHECK(opens(c) == 0);
  xs_close(&m);
  c.machine_fpgas = 3;
  expect_error(c, "should have 3 FPGAs, 2 are listed");
  c.machine_fpgas = 2;
  CHECK(opens(c) == 0);
  xs_close(&m);
}
static void too_many_asked(void) {
  fake_new(3, dir);
  fake->fpga[1].afi = AFI_OTHER;
  fake->fpga[1].reg[0] = 0;
  expect_error(config(3), "3 FPGAs asked for, 2 have the exchange loaded");
  CHECK(!strstr(fake->log, "off"));
}
static void one_left_on(void) {                                /* rule 8: an FPGA this program does not use, on since an earlier one */
  fake_new(4, dir);
  for (int i = 0; i < 4; i++) { fake->fpga[i].on = 1; fake->fpga[i].reg[3] = 5; }
  CHECK(opens(config(1)) == 0);
  CHECK(m.host.n == 1 && m.host.tutte == 4);
  for (int i = 0; i < 4; i++) CHECK(!fake->fpga[i].on);
  CHECK(fake->mapped_while_on == 0);
  xs_close(&m);
}
static void never_stops(void) {
  fake_new(3, dir);
  fake->fpga[2].on = fake->fpga[2].never_stops = 1;
  expect_error(config(1), "load their AFI again: slot 2");
  CHECK(!strstr(fake->log, "map") && fake->mapped_while_on == 0);
  fake_new(2, dir);                                            /* and while closing: said, and the rest is released */
  CHECK(opens(config(2)) == 0 && fnxs_accendi(&m.host) == 0);
  fake->fpga[1].never_stops = 1;
  CHECK(xs_close(&m) == -1 && strstr(m.error, "slot 1") && !strstr(m.error, "slot 0"));
  check_released();
}
static void memory_errors(void) {
  char path[500];
  fake_new(2, dir);
  CHECK(opens(config(2)) == 0);                                /* makes the files */
  xs_close(&m);
  fake->not_hugetlbfs = 1; expect_error(config(2), "not on a hugetlbfs"); fake->not_hugetlbfs = 0;
  fake->wrong_page = 1; expect_error(config(2), "2 MiB pages"); fake->wrong_page = 0;
  fake->map_error = 1; expect_error(config(2), "cannot map"); fake->map_error = 0;
  fake->pa_zero = 1; expect_error(config(2), "physical address 0x0 "); fake->pa_zero = 0;
  fake->pa_skewed = 1; expect_error(config(2), "is not usable"); fake->pa_skewed = 0;
  snprintf(path, sizeof path, "%s/ring-1", rings);
  CHECK(truncate(path, 4096) == 0);
  expect_error(config(2), "4096 bytes long");
  unlink(path);
  struct xs_config c = config(2);
  c.ring_dir = "/nonexistent";
  expect_error(c, "cannot open /nonexistent/ring-0");
  CHECK(opens(config(2)) == 0);                                /* after all of that, nothing is stuck */
  xs_close(&m);
}
static void configuration_space(void) {
  fake_new(2, dir);
  fake->config_read_only = 1;
  expect_error(config(1), "slot 0: cannot turn on bits 0x2");
  fake_set_command(0, 0x0142); fake_set_command(1, 0x0142);
  expect_error(config(1), "slot 0: cannot turn on bits 0x4");
  fake->config_read_only = 0;
  fake_set_command(0, 0x0146);                                 /* already on: not written again */
  CHECK(opens(config(1)) == 0);
  CHECK(!strstr(fake->log, "command"));
  CHECK(fake_command(0) == 0x0146 && fake_command(1) == 0x0142);                                    /* the master only where it is needed */
  xs_close(&m);
}
static void reload(void) {                                     /* the AFI is loaded again: registers at reset, bus master and memory off */
  fake_new(2, dir);
  CHECK(opens(config(2)) == 0 && fnxs_accendi(&m.host) == 0);
  CHECK(m.host.sessione == 1);
  CHECK(xs_close(&m) == 0);
  fake_reload(1);
  CHECK(opens(config(2)) == 0);
  CHECK(fake_command(1) == 0x0146);
  CHECK(fnxs_accendi(&m.host) == 0 && m.host.sessione == 2);   /* one more than the highest */
  fake->fpga[1].never_stops = 1;                               /* rule 9: it does not stop; close, load, open */
  CHECK(xs_close(&m) == -1);
  check_released();
  fake->fpga[1].never_stops = 0;
  fake_reload(1);
  CHECK(opens(config(2)) == 0 && fnxs_accendi(&m.host) == 0);
  xs_close(&m);
}
static void nodes(void) {
  fake_new(4, dir);
  CHECK(opens(config(3)) == 0);
  CHECK(strstr(fake->log, "prefer:1 map:0 prefer:1 map:1 prefer:2 map:2 prefer:2 map:8") != NULL);
  CHECK(m.node[0] == 0 && m.node[2] == 1 && m.node[3] == -1 && m.node[8] == 1);
  CHECK(m.wanted_node[0] == 0 && m.wanted_node[2] == 1 && m.wanted_node[8] == 1);
  CHECK(fake->policy_mode == MPOL_INTERLEAVE && fake->policy_node_mask == 3);                       /* put back as it was */
  xs_close(&m);
  fake->no_mempolicy = 1;                                      /* a kernel without NUMA */
  CHECK(opens(config(1)) == 0 && m.node[0] == -1 && !strstr(fake->log, "back"));
  xs_close(&m);
}
static void unknown_node(void) {                               /* after an FPGA with a node, one without: no preference, not that one */
  fake_new(2, dir);
  fake_set_node(1, -1);
  CHECK(opens(config(2)) == 0);
  CHECK(strstr(fake->log, "prefer:1 map:0 back map:1 prefer:2 map:8 back") != NULL);
  CHECK(m.wanted_node[0] == 0 && m.wanted_node[1] == -1);
  xs_close(&m);
}
static void register_errors(void) {
  fake_new(1, dir);
  CHECK(opens(config(1)) == 0 && m.register_errors == 0);
  fake->peek_errors = 1;
  CHECK(m.host.p.leggi(m.host.p.ctx, 0, 0) == 0xFFFFFFFFu);
  CHECK(m.register_errors == 1);
  CHECK(m.host.p.leggi(m.host.p.ctx, 0, 0) == FNXS_IDENTITA && m.register_errors == 1);
  fake->peek_errors = 3;                                       /* an unreadable state is not "stopped" */
  CHECK(fnxs_spegni(&m.host) == 0 && fake->peek_errors == 0);
  xs_close(&m);
}
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return (double)t.tv_sec * 1e6 + (double)t.tv_nsec / 1e3; }
static void waits(void) {
  fake_new(1, dir);
  CHECK(opens(config(1)) == 0);
  for (unsigned us = 1; us < 2000000; us = us * 7 + 3) {
    fake->interrupted_sleeps = 3;
    fake->sleeps = 0;
    double t = now();
    m.host.p.aspetta_us(m.host.p.ctx, us);
    CHECK(now() - t >= us);
    CHECK(fake->sleeps == 4);
  }
  xs_close(&m);
}
static void handles(void) {                                    /* the SDK has 80 BAR handles: opening and closing must not use them up */
  fake_new(8, dir);
  for (int i = 0; i < 100; i++) { CHECK(opens(config(8)) == 0); CHECK(xs_close(&m) == 0); }
  check_released();
  struct fpga_mgmt_image_info info;                            /* the caller has used fpga_mgmt: xs_open must not lose its handles */
  CHECK(fpga_mgmt_init() == 0 && fpga_mgmt_describe_local_image(0, &info, 0) == 0 && fake->bars_open == 1);
  CHECK(opens(config(8)) == 0 && xs_close(&m) == 0);
  check_released();
}
/* a child that opens, turns the FPGAs on, writes in its rings and stays there */
static pid_t start_program(int fpgas) {
  int ready[2];
  char ok = 0;
  if (pipe(ready)) exit(2);
  fflush(stdout);
  pid_t pid = fork();
  if (pid == 0) {
    int good = opens(config(fpgas)) == 0 && fnxs_accendi(&m.host) == 0;
    if (good) memset(m.host.vir[0] + 4096, 0x77, 4096);
    ok = good ? 'y' : 'n';
    if (write(ready[1], &ok, 1) != 1) _exit(2);
    pause();
    _exit(0);
  }
  close(ready[1]);
  if (read(ready[0], &ok, 1) != 1) ok = 'n';
  close(ready[0]);
  CHECK(ok == 'y');
  return pid;
}
static void two_programs(void) {
  fake_new(2, dir);
  pid_t pid = start_program(2);
  CHECK(fake->fpga[0].on && fake->fpga[1].on);
  struct xs_config c = config(1);
  fake->log[0] = 0;
  CHECK(xs_open(&m, &c) == -1 && strstr(m.error, "another program"));
  CHECK(fake->log[0] == 0 && fake->fpga[0].on && fake->fpga[1].on);                                  /* the first one goes on undisturbed */
  kill(pid, SIGKILL);
  waitpid(pid, NULL, 0);
}
static void killed(void) {
  char path[500];
  uint8_t b[8192];
  fake_new(3, dir);
  pid_t pid = start_program(3);
  kill(pid, SIGKILL);
  waitpid(pid, NULL, 0);
  CHECK(fake->fpga[0].on && fake->fpga[1].on && fake->fpga[2].on);                                   /* still running, on memory that must still exist */
  snprintf(path, sizeof path, "%s/ring-0", rings);
  FILE *f = fopen(path, "r");
  CHECK(f && fread(b, 1, sizeof b, f) == sizeof b && b[4096] == 0x77 && b[8191] == 0x77);
  if (f) fclose(f);
  fake->bars_open = 0;                                         /* the handles died with the program */
  CHECK(opens(config(1)) == 0);                                /* the next one uses fewer FPGAs */
  CHECK(fake->mapped_while_on == 0);
  CHECK(!fake->fpga[1].on && !fake->fpga[2].on);
  CHECK(m.host.vir[0][4096] == 0x77);                          /* the same memory */
  CHECK(fnxs_accendi(&m.host) == 0 && m.host.sessione == 2);
  CHECK(m.host.vir[0][4096] == 0);
  xs_close(&m);
}

int main(int argc, char **argv) {
  static const struct { const char *name; void (*run)(void); } cases[] = {
#define CASE(x) {#x, x}
    CASE(normal), CASE(order), CASE(fewer_rings), CASE(bad_configuration), CASE(skipped_slots), CASE(every_bad_state), CASE(unreadable), CASE(lost_devices),
    CASE(too_many_asked), CASE(one_left_on), CASE(never_stops), CASE(memory_errors), CASE(configuration_space), CASE(reload), CASE(nodes), CASE(unknown_node),
    CASE(register_errors), CASE(waits), CASE(handles), CASE(two_programs), CASE(killed)};
  if (argc < 2) { fprintf(stderr, "usage: host_test <empty directory> [case]\n"); return 2; }
  snprintf(base, sizeof base, "%s", argv[1]);
  for (unsigned i = 0; i < sizeof cases / sizeof *cases; i++) {
    if (argc > 2 && strcmp(argv[2], cases[i].name)) continue;
    static int count;
    snprintf(dir, sizeof dir, "%s/%d", base, count++);          /* a machine never sees the files of another */
    snprintf(rings, sizeof rings, "%s/rings", dir);
    snprintf(lock, sizeof lock, "%s/lock", dir);
    mkdir(dir, 0700);
    mkdir(rings, 0700);
    bad_here = 0;
    files_before = open_files();
    cases[i].run();
    printf("%s  host: %s\n", bad_here ? "FAIL" : "ok  ", cases[i].name);
    fflush(stdout);
    bad += bad_here != 0;
  }
  return bad != 0;
}
