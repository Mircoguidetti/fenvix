#define FAKE_SDK_C
#include "redirect.h"
#include "fake_sdk.h"

#include <errno.h>
#include <fpga_dma_mem.h>
#include <fpga_mgmt.h>
#include <fpga_pci.h>
#include <linux/magic.h>
#include <linux/mempolicy.h>
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>

struct fake_machine *fake;

void fake_log(const char *format, ...) {
  size_t used = strlen(fake->log);
  va_list v;
  va_start(v, format);
  vsnprintf(fake->log + used, sizeof fake->log - used, format, v);
  va_end(v);
  used = strlen(fake->log);
  if (used + 1 < sizeof fake->log) { fake->log[used] = ' '; fake->log[used + 1] = 0; }
}

/* ------------------------------------------------------------------ the fake /sys/bus/pci/devices */
static void put(const char *dir, const char *name, const void *data, size_t n) {
  char path[600];
  snprintf(path, sizeof path, "%s/%s", dir, name);
  FILE *f = fopen(path, "w");
  if (!f || fwrite(data, 1, n, f) != n || fclose(f)) { perror(path); exit(2); }
}
static void function_dir(char *path, size_t size, int slot, int function) {
  snprintf(path, size, "%s/0000:%02x:00.%d", fake->root, (unsigned)fake->fpga[slot].bus, function);
}
static void make_function(int slot, int function) {
  char dir[400], number[16];
  uint8_t config[64] = {0};
  function_dir(dir, sizeof dir, slot, function);
  mkdir(dir, 0700);
  put(dir, "vendor", "0x1d0f\n", 7);
  put(dir, "device", function ? "0x9248\n" : "0x9048\n", 7);
  put(dir, "subsystem_vendor", "0x1d0f\n", 7);
  put(dir, "subsystem_device", "0x9048\n", 7);
  put(dir, "resource0", "x", 1);
  config[4] = 0x40; config[5] = 0x01;                          /* two bits of the command register that must survive */
  put(dir, "config", config, sizeof config);
  put(dir, "numa_node", number, (size_t)snprintf(number, sizeof number, "%d\n", fake->fpga[slot].node));
}
static int config_file(int slot) {
  char path[500];
  function_dir(path, sizeof path, slot, 0);
  strcat(path, "/config");
  return open(path, O_RDWR);
}
unsigned fake_command(int slot) {
  uint8_t c[2] = {0, 0};
  int fd = config_file(slot);
  if (fd < 0 || pread(fd, c, 2, 4) != 2) { perror("config"); exit(2); }
  close(fd);
  return c[0] | (unsigned)c[1] << 8;
}
void fake_set_command(int slot, unsigned v) {
  uint8_t c[2] = {(uint8_t)v, (uint8_t)(v >> 8)};
  int fd = config_file(slot);
  if (fd < 0 || pwrite(fd, c, 2, 4) != 2) { perror("config"); exit(2); }
  close(fd);
}
void fake_set_node(int slot, int node) {
  fake->fpga[slot].node = node;
  make_function(slot, 0);
}
void fake_remove(int slot, int management_too) {
  char command[700], dir[400];
  for (int function = 0; function <= management_too; function++) {
    function_dir(dir, sizeof dir, slot, function);
    snprintf(command, sizeof command, "rm -r '%s'", dir);
    if (system(command)) exit(2);
  }
}
static void reset_registers(struct fake_fpga *f) {
  memset(f->reg, 0, sizeof f->reg);
  f->reg[0] = f->afi == AFI_EXCHANGE ? 0x464E5853u : 0;
  f->reg[1] = 1;
  f->reg[3] = 2;
  f->on = 0;
}
void fake_reload(int slot) { reset_registers(&fake->fpga[slot]); fake_set_command(slot, 0x0140); fake->fpga[slot].lost_bar = 1; }
void fake_new(int n, const char *dir) {
  if (!fake) fake = mmap(NULL, sizeof *fake, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANONYMOUS, -1, 0);
  memset(fake, 0, sizeof *fake);
  snprintf(fake->root, sizeof fake->root, "%s/devices", dir);
  char command[300];                                           /* the machine of before, in the same directory */
  snprintf(command, sizeof command, "rm -rf '%s'", fake->root);
  if (system(command) || mkdir(fake->root, 0700)) { perror(fake->root); exit(2); }
  fake->n = n;
  for (int i = 0; i < n; i++) {
    fake->fpga[i].bus = 0x34 + 2 * i;
    fake->fpga[i].node = i >= (n + 1) / 2;
    fake->fpga[i].status = FPGA_STATUS_LOADED;
    make_function(i, 0);
    make_function(i, 1);
    reset_registers(&fake->fpga[i]);
  }
}

/* ------------------------------------------------------------------ system calls */
static const char *redirected(const char *path, char *to, size_t size) {
  static const char sys[] = "/sys/bus/pci/devices", rescan[] = "/sys/bus/pci/rescan";
  if (!strncmp(path, sys, sizeof sys - 1)) snprintf(to, size, "%s%s", fake->root, path + sizeof sys - 1);
  else if (!strcmp(path, rescan)) snprintf(to, size, "/dev/null");              /* never the real one */
  else return path;
  return to;
}
FILE *fake_fopen(const char *path, const char *mode) { char t[600]; return fopen(redirected(path, t, sizeof t), mode); }
DIR *fake_opendir(const char *path) { char t[600]; return opendir(redirected(path, t, sizeof t)); }
int fake_stat(const char *path, struct stat *st) { char t[600]; return stat(redirected(path, t, sizeof t), st); }
int fake_open(const char *path, int flags, ...) {
  char t[600];
  va_list v;
  va_start(v, flags);
  mode_t mode = flags & O_CREAT ? va_arg(v, mode_t) : 0;
  va_end(v);
  return open(redirected(path, t, sizeof t), flags, mode);
}
int fake_fstatfs(int fd, struct statfs *fs) {
  int r = fstatfs(fd, fs);
  fs->f_type = fake->not_hugetlbfs ? TMPFS_MAGIC : HUGETLBFS_MAGIC;
  fs->f_bsize = fake->wrong_page ? 1 << 30 : 2 << 20;
  return r;
}
ssize_t fake_pwrite(int fd, const void *data, size_t n, off_t at) {
  if (at == 4) fake_log("command:%02x", ((const uint8_t *)data)[0]);
  return fake->config_read_only ? (ssize_t)n : pwrite(fd, data, n, at);
}
int fake_clock_nanosleep(clockid_t clock, int flags, const struct timespec *t, struct timespec *left) {
  if (flags != TIMER_ABSTIME) return 0;                        /* the pauses of the SDK while it looks for a lost device */
  fake->sleeps++;
  if (fake->interrupted_sleeps > 0) { fake->interrupted_sleeps--; return EINTR; }
  return clock_nanosleep(clock, flags, t, left);
}
long fake_syscall(long number, ...) {
  va_list v;
  long a[5];
  va_start(v, number);
  int n = number == SYS_get_mempolicy ? 5 : 3;
  for (int i = 0; i < n; i++) a[i] = va_arg(v, long);
  va_end(v);
  if (number == SYS_set_mempolicy) {
    fake->policy_mode = (int)a[0];
    fake->policy_node_mask = a[1] ? *(unsigned long *)a[1] : 0;
    if (a[0] == MPOL_PREFERRED) fake_log("prefer:%lx", fake->policy_node_mask);
    else fake_log("back");
    return fake->no_mempolicy ? -1 : 0;                        /* this machine has one node: only recorded */
  }
  if (number == SYS_get_mempolicy && a[4] == 0) {              /* the policy of the process: interleave on nodes 0 and 1, to be put back */
    if (fake->no_mempolicy) return -1;
    *(int *)a[0] = MPOL_INTERLEAVE;
    *(unsigned long *)a[1] = 3;
    return 0;
  }
  if (number == SYS_get_mempolicy) {                           /* where a page is: where it was preferred */
    if (fake->no_mempolicy) return -1;
    *(int *)a[0] = a[4] == (MPOL_F_NODE | MPOL_F_ADDR) && a[3] ? fake->policy_node_mask == 2 : MPOL_PREFERRED + 40;
    return 0;
  }
  if (number == SYS_getcpu) { *(unsigned *)a[1] = 1; return 0; }
  abort();
}

/* ------------------------------------------------------------------ fpga_mgmt */
static int mgmt_ready, mgmt_bar[8];
int fpga_mgmt_init(void) { mgmt_ready = 1; memset(mgmt_bar, 0, sizeof mgmt_bar); return 0; }         /* forgets, like the real one */
int fpga_mgmt_close(void) {
  if (mgmt_ready) for (int i = 0; i < 8; i++) if (mgmt_bar[i]) { mgmt_bar[i] = 0; fake->bars_open--; }
  mgmt_ready = 0;
  return 0;
}
int fpga_mgmt_describe_local_image(int slot, struct fpga_mgmt_image_info *info, uint32_t flags) {
  (void)flags;
  fake->describes++;
  if (!mgmt_ready) return FPGA_ERR_SOFTWARE_PROBLEM;
  if (slot >= fake->n) { fake->describe_of_empty++; return slot % 2 ? FPGA_ERR_PCI_MISSING : FPGA_ERR_UNRESPONSIVE; }
  if (!mgmt_bar[slot]) { if (fake->bars_open >= FPGA_PCI_BARS_MAX) return -ENOMEM; mgmt_bar[slot] = 1; fake->bars_open++; }
  if (fake->fpga[slot].describe_error) return fake->fpga[slot].describe_error;
  info->status = fake->fpga[slot].status;
  info->slot_id = slot;
  return fpga_pci_get_slot_spec(slot, &info->spec);
}

/* ------------------------------------------------------------------ BAR0; the handle of slot s is 100 + s */
int fpga_pci_attach(int slot, int pf, int bar, uint32_t flags, pci_bar_handle_t *handle) {
  if (pf != FPGA_APP_PF || bar != APP_PF_BAR0 || flags || slot >= fake->n) return -EINVAL;
  if (fake->bars_open >= FPGA_PCI_BARS_MAX) return -ENOMEM;
  fake->bars_open++;
  fake->fpga[slot].lost_bar = 0;
  *handle = 100 + slot;
  return 0;
}
int fpga_pci_detach(pci_bar_handle_t h) { if (h < 100 || h >= 100 + fake->n) abort(); fake->bars_open--; return 0; }
int fpga_pci_peek(pci_bar_handle_t h, uint64_t offset, uint32_t *v) {
  struct fake_fpga *f = &fake->fpga[h - 100];
  if (h < 100 || h >= 100 + fake->n || offset % 4 || f->lost_bar) abort();             /* lost_bar: SIGBUS on the real machine */
  if (fake->peek_errors > 0) { fake->peek_errors--; return -EINVAL; }
  if (f->afi == AFI_MUTE || !(fake_command(h - 100) & 2)) { *v = 0xFFFFFFFFu; return 0; }
  *v = offset >= 0x200 && offset < 0x400 ? f->reg[(offset - 0x200) / 4] : 0xBAD0BAD0u;
  if (offset == 0x200) fake_log("id:%d", h - 100);
  return 0;
}
int fpga_pci_poke(pci_bar_handle_t h, uint64_t offset, uint32_t v) {
  struct fake_fpga *f = &fake->fpga[h - 100];
  unsigned r = (unsigned)(offset - 0x200) / 4;
  if (h < 100 || h >= 100 + fake->n || offset % 4 || offset < 0x200 || offset >= 0x400 || f->afi != AFI_EXCHANGE || f->lost_bar) abort();
  if (r == 2) {
    fake_log("%s:%d", v & 1 ? "on" : "off", h - 100);
    f->on = (v & 1) || f->never_stops;
    f->reg[3] = f->on ? 5 : 2;
  } else f->reg[r] = v;
  return 0;
}

#ifndef REAL_MEMORY
/* ------------------------------------------------------------------ the memory: what the real fpga_dma_mem_map does, on an ordinary file */
int fpga_dma_mem_map(int fd, size_t size, uint64_t *va, uint64_t *pa) {
  char link[64], path[600];
  snprintf(link, sizeof link, "/proc/self/fd/%d", fd);
  ssize_t n = readlink(link, path, sizeof path - 1);
  if (n < 0) return FPGA_ERR_SOFTWARE_PROBLEM;
  path[n] = 0;
  const char *name = strrchr(path, '/') + 1;
  int reader = !strcmp(name, "ring-host") ? 8 : atoi(name + 5);
  if (fake->map_error) return FPGA_ERR_SOFTWARE_PROBLEM;
  for (int i = 0; i < 8; i++) fake->mapped_while_on += fake->fpga[i].on;
  void *p = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
  if (p == MAP_FAILED) return FPGA_ERR_SOFTWARE_PROBLEM;
  *(uint32_t *)p = 0;
  *va = (uint64_t)(uintptr_t)p;
  *pa = fake->pa_zero ? 0 : 0x4000000000ull + ((uint64_t)(8 - reader) << 22) + (fake->pa_skewed ? 4096 : 0);
  fake_log("map:%d", reader);
  return 0;
}
int fpga_dma_mem_unmap(uint64_t *va, size_t size) {
  fake->unmapped_files++;
  int r = munmap((void *)(uintptr_t)*va, size);
  *va = 0;
  return r;
}
#endif
