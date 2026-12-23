/* See exchange_platform.h. Uses the AWS SDK (aws-fpga, branch f2) as it is. */
#define _GNU_SOURCE
#include "exchange_platform.h"

#include <errno.h>
#include <fcntl.h>
#include <fpga_dma_mem.h>
#include <fpga_mgmt.h>
#include <fpga_pci.h>
#include <linux/magic.h>
#include <linux/mempolicy.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/vfs.h>
#include <time.h>
#include <unistd.h>

enum { PCI_COMMAND = 4, PCI_COMMAND_MEMORY = 2, PCI_COMMAND_MASTER = 4 };       /* offset and bits, PCI specification */
enum { NODE_WORDS = 16, NODE_BITS = NODE_WORDS * 8 * (int)sizeof(unsigned long) };

static int fail(struct xs_machine *m, const char *format, ...) __attribute__((format(printf, 2, 3)));
static int fail(struct xs_machine *m, const char *format, ...) {
  va_list v;
  va_start(v, format);
  vsnprintf(m->error, sizeof m->error, format, v);
  va_end(v);
  return -1;
}

/* ------------------------------------------------------------------ the three functions fnxs_host needs */
static uint32_t read_register(void *ctx, int fpga, unsigned reg) {
  struct xs_machine *m = (struct xs_machine *)ctx;
  uint32_t v = 0;
  if (fpga_pci_peek(m->bar[fpga], XS_REGISTERS + 4 * reg, &v) == 0) return v;
  m->register_errors++;
  return 0xFFFFFFFFu;                       /* fnxs_host reads this as "neither on nor stopped" */
}

static void write_register(void *ctx, int fpga, unsigned reg, uint32_t v) {
  struct xs_machine *m = (struct xs_machine *)ctx;
  if (fpga_pci_poke(m->bar[fpga], XS_REGISTERS + 4 * reg, v) != 0) m->register_errors++;
  /* On and off: the next read must see it. PCIe keeps the order; what the shell does between its write and read channels is not
   * documented, so one read is spent to let the write land. */
  if (reg == FNXS_R_COMANDO) (void)read_register(ctx, fpga, FNXS_R_ID);
}

static void wait_us(void *ctx, unsigned us) {
  struct timespec t;
  (void)ctx;
  clock_gettime(CLOCK_MONOTONIC, &t);
  t.tv_nsec += (long)(us % 1000000) * 1000;
  t.tv_sec += us / 1000000 + t.tv_nsec / 1000000000;
  t.tv_nsec %= 1000000000;
  while (clock_nanosleep(CLOCK_MONOTONIC, TIMER_ABSTIME, &t, NULL) == EINTR) {}
}

/* ------------------------------------------------------------------ PCI configuration space, through sysfs */
static void device_path(char *path, size_t size, const char *pci_dir, const struct fpga_pci_resource_map *d, const char *file) {
  snprintf(path, size, "%s/%04x:%02x:%02x.%x/%s", pci_dir, (unsigned)d->domain, (unsigned)d->bus, (unsigned)d->dev, (unsigned)d->func, file);
}

/* Turns on `bits` of the command register and leaves the others alone. */
static int enable_command_bits(struct xs_machine *m, const char *pci_dir, const struct fpga_pci_resource_map *d, unsigned bits, int slot) {
  char path[512];
  uint8_t c[2];
  device_path(path, sizeof path, pci_dir, d, "config");
  int fd = open(path, O_RDWR | O_CLOEXEC);
  if (fd < 0) return fail(m, "slot %d: cannot open %s: %s", slot, path, strerror(errno));
  int ok = pread(fd, c, 2, PCI_COMMAND) == 2;
  if (ok && (c[0] & bits) != bits) {
    c[0] = (uint8_t)(c[0] | bits);
    ok = pwrite(fd, c, 2, PCI_COMMAND) == 2 && pread(fd, c, 2, PCI_COMMAND) == 2 && (c[0] & bits) == bits;
  }
  close(fd);
  return ok ? 0 : fail(m, "slot %d: cannot turn on bits 0x%x of the PCI command register (%s)", slot, bits, path);
}

static int device_node(const char *pci_dir, const struct fpga_pci_resource_map *d) {
  char path[512];
  int node = -1;
  device_path(path, sizeof path, pci_dir, d, "numa_node");
  FILE *f = fopen(path, "re");
  if (!f) return -1;
  if (fscanf(f, "%d", &node) != 1) node = -1;
  fclose(f);
  return node;
}

/* ------------------------------------------------------------------ step 2: which FPGAs have the exchange */
static int list_fpgas(struct xs_machine *m, const struct xs_config *c, const char *pci_dir, struct fpga_pci_resource_map *device) {
  struct fpga_slot_spec spec[FPGA_SLOT_MAX];
  int present = 0, r;
  memset(spec, 0, sizeof spec);
  if ((r = fpga_mgmt_init()) != 0) return fail(m, "fpga_mgmt_init: error %d", r);
  /* An error here is an FPGA that is there and cannot be read. Asking slot by slot cannot tell it from an empty slot. */
  if ((r = fpga_pci_get_all_slot_specs(spec, FPGA_SLOT_MAX)) != 0)
    return fail(m, "cannot list the FPGAs: error %d (%s)", r, FPGA_ERR2STR(r));
  for (int slot = 0; slot < FPGA_SLOT_MAX; slot++) {
    const struct fpga_pci_resource_map *g = &spec[slot].map[FPGA_MGMT_PF];
    struct fpga_mgmt_image_info info;
    uint32_t id = 0;
    int bar = PCI_BAR_HANDLE_INIT;
    if (!g->domain && !g->bus && !g->dev && !g->func) break;                      /* the list has no holes */
    present++;
    memset(&info, 0, sizeof info);
    if ((r = fpga_mgmt_describe_local_image(slot, &info, 0)) != 0)
      return fail(m, "slot %d: cannot read its state: error %d (%s)", slot, r, FPGA_ERR2STR(r));
    if (info.status == FPGA_STATUS_CLEARED) continue;
    if (info.status != FPGA_STATUS_LOADED)
      return fail(m, "slot %d is \"%s\": it cannot be known to be stopped; load or clear it first", slot, FPGA_STATUS2STR(info.status));
    if (enable_command_bits(m, pci_dir, &info.spec.map[FPGA_APP_PF], PCI_COMMAND_MEMORY, slot)) return -1;       /* or BAR0 is mute */
    if ((r = fpga_pci_attach(slot, FPGA_APP_PF, APP_PF_BAR0, 0, &bar)) != 0) return fail(m, "slot %d: cannot attach BAR0: error %d", slot, r);
    r = fpga_pci_peek(bar, XS_REGISTERS + 4 * FNXS_R_ID, &id);
    if (r != 0 || id == 0xFFFFFFFFu) {
      fpga_pci_detach(bar);
      return fail(m, "slot %d does not answer on BAR0: load its AFI again", slot);
    }
    if (id != FNXS_IDENTITA) { fpga_pci_detach(bar); continue; }                   /* an AFI without the exchange */
    device[m->attached] = info.spec.map[FPGA_APP_PF];
    m->slot[m->attached] = slot;
    m->bar[m->attached++] = bar;
  }
  if (c->machine_fpgas && present != c->machine_fpgas) return fail(m, "the machine should have %d FPGAs, %d are listed", c->machine_fpgas, present);
  if (m->attached < c->fpgas) return fail(m, "%d FPGAs asked for, %d have the exchange loaded", c->fpgas, m->attached);
  return 0;
}

static int find_fpgas(struct xs_machine *m, const struct xs_config *c, const char *pci_dir, struct fpga_pci_resource_map *device) {
  /* fpga_mgmt keeps one BAR handle open per slot, out of 80 in all, and fpga_mgmt_init forgets them without closing them */
  (void)fpga_mgmt_close();
  int r = list_fpgas(m, c, pci_dir, device);
  (void)fpga_mgmt_close();
  return r;
}

/* ------------------------------------------------------------------ steps 4 and 5: the ring files */
struct policy { int saved, mode; unsigned long mask[NODE_WORDS]; };                /* the memory policy of the caller */

static void put_back(const struct policy *p) {
  int none = p->mode == MPOL_DEFAULT;
  if (p->saved) (void)syscall(SYS_set_mempolicy, p->mode, none ? NULL : p->mask, none ? 0ul : (unsigned long)NODE_BITS);
}

/* A preference: when it cannot be kept the ring is slower, still right. Unknown node: the policy of the caller. */
static void prefer_node(int node, const struct policy *caller) {
  unsigned long mask[NODE_WORDS] = {0};
  if (node < 0 || node >= NODE_BITS) { put_back(caller); return; }
  mask[node / (8 * (int)sizeof(long))] = 1ul << (node % (8 * (int)sizeof(long)));
  (void)syscall(SYS_set_mempolicy, MPOL_PREFERRED, mask, (unsigned long)NODE_BITS);
}

static int map_ring(struct xs_machine *m, const char *dir, int reader) {
  char path[512];
  struct statfs fs;
  struct stat st;
  int fd, r;
  uint64_t pa = 0;
  if (reader == FNXS_HOST) snprintf(path, sizeof path, "%s/ring-host", dir);
  else snprintf(path, sizeof path, "%s/ring-%d", dir, m->slot[reader]);            /* by slot: the file stays on the node of its FPGA */
  fd = open(path, O_RDWR | O_CREAT | O_CLOEXEC, 0600);
  if (fd < 0) return fail(m, "cannot open %s: %s", path, strerror(errno));
  m->ring_fd[reader] = fd;
  if (fstatfs(fd, &fs) != 0 || fs.f_type != HUGETLBFS_MAGIC || fs.f_bsize != XS_PAGE)
    return fail(m, "%s is not on a hugetlbfs with 2 MiB pages: run prepare_machine.sh", path);
  if (fstat(fd, &st) != 0) return fail(m, "%s: %s", path, strerror(errno));
  if (st.st_size == 0 && ftruncate(fd, XS_PAGE) != 0) return fail(m, "cannot size %s: %s", path, strerror(errno));
  if (st.st_size != 0 && st.st_size != XS_PAGE) return fail(m, "%s is %lld bytes long, not one page", path, (long long)st.st_size);
  if ((r = fpga_dma_mem_map(fd, XS_PAGE, &m->va[reader], &pa)) != 0) {
    m->va[reader] = 0;
    return fail(m, "cannot map %s: error %d (no free huge page, or no permission)", path, r);
  }
  if (pa == 0 || pa % XS_PAGE != 0) return fail(m, "%s: physical address 0x%llx is not usable (root is needed)", path, (unsigned long long)pa);
  /* on an error node[] stays -1 */
  (void)syscall(SYS_get_mempolicy, &m->node[reader], NULL, 0ul, (void *)(uintptr_t)m->va[reader], (unsigned long)(MPOL_F_NODE | MPOL_F_ADDR));
  m->host.vir[reader] = (uint8_t *)(uintptr_t)m->va[reader];
  m->host.fis[reader] = pa;
  return 0;
}

static int map_rings(struct xs_machine *m, const char *dir, const char *pci_dir, const struct fpga_pci_resource_map *device) {
  struct policy caller = {0};
  unsigned cpu = 0, node = 0;
  int r = 0;
  caller.saved = syscall(SYS_get_mempolicy, &caller.mode, caller.mask, (unsigned long)NODE_BITS, NULL, 0ul) == 0;
  for (int i = 0; i <= m->host.n && r == 0; i++) {
    int reader = i < m->host.n ? i : FNXS_HOST;
    if (reader != FNXS_HOST) m->wanted_node[reader] = device_node(pci_dir, &device[reader]);
    else if (syscall(SYS_getcpu, &cpu, &node, NULL) == 0) m->wanted_node[reader] = (int)node;
    prefer_node(m->wanted_node[reader], &caller);
    r = map_ring(m, dir, reader);
  }
  put_back(&caller);
  return r;
}

/* ------------------------------------------------------------------ open and close */
static void release(struct xs_machine *m) {
  for (int i = 0; i < 9; i++) {
    if (m->va[i]) (void)fpga_dma_mem_unmap(&m->va[i], XS_PAGE);
    if (m->ring_fd[i] >= 0) close(m->ring_fd[i]);
    m->va[i] = 0; m->ring_fd[i] = -1; m->host.vir[i] = NULL; m->host.fis[i] = 0;
  }
  while (m->attached > 0) fpga_pci_detach(m->bar[--m->attached]);
  m->host.n = m->host.tutte = 0;            /* fnxs_accendi refuses to start on a closed machine */
  if (m->lock_fd >= 0) close(m->lock_fd);
  m->lock_fd = -1;
}

static int stop_all(struct xs_machine *m) {
  int len = 0;
  if (fnxs_spegni(&m->host) == 0) return 0;
  len = snprintf(m->error, sizeof m->error, "FPGAs that do not stop, load their AFI again: slot");
  for (int i = 0; i < m->host.tutte && len < (int)sizeof m->error; i++)
    if (fnxs_stato(&m->host, i) != FNXS_FERMO) len += snprintf(m->error + len, sizeof m->error - (size_t)len, " %d", m->slot[i]);
  return -1;
}

static int open_steps(struct xs_machine *m, const struct xs_config *c) {
  const char *pci_dir = c->pci_dir ? c->pci_dir : XS_PCI_DIR, *lock_path = c->lock_path ? c->lock_path : XS_LOCK_PATH;
  struct fpga_pci_resource_map device[XS_MAX_FPGAS];
  int a = c->a ? c->a : XS_MAX_A;
  if (c->fpgas < 1 || c->fpgas > XS_MAX_FPGAS || a < 9 || a > XS_MAX_A) return fail(m, "bad configuration: %d FPGAs, a = %d", c->fpgas, a);
  /* 1. one host program at a time; the kernel drops the lock if this one dies */
  m->lock_fd = open(lock_path, O_RDWR | O_CREAT | O_CLOEXEC, 0600);
  if (m->lock_fd < 0) return fail(m, "cannot open %s: %s", lock_path, strerror(errno));
  if (flock(m->lock_fd, LOCK_EX | LOCK_NB) != 0) return fail(m, "another program is using the FPGAs (%s): %s", lock_path, strerror(errno));
  /* 2 */
  if (find_fpgas(m, c, pci_dir, device)) return -1;
  m->host.p.ctx = m;
  m->host.p.leggi = read_register;
  m->host.p.scrivi = write_register;
  m->host.p.aspetta_us = wait_us;
  m->host.n = c->fpgas;
  m->host.tutte = m->attached;
  m->host.a = a;
  /* 3. before touching the files: mapping a file writes in it, and an FPGA left on is still using it */
  if (stop_all(m)) return -1;
  /* 4, 5 */
  if (map_rings(m, c->ring_dir ? c->ring_dir : XS_RING_DIR, pci_dir, device)) return -1;
  /* 6 */
  for (int i = 0; i < m->host.n; i++) if (enable_command_bits(m, pci_dir, &device[i], PCI_COMMAND_MASTER, m->slot[i])) return -1;
  return 0;
}

int xs_open(struct xs_machine *m, const struct xs_config *config) {
  memset(m, 0, sizeof *m);
  m->lock_fd = -1;
  for (int i = 0; i < 9; i++) m->ring_fd[i] = m->wanted_node[i] = m->node[i] = -1;
  if (open_steps(m, config) == 0) return 0;
  release(m);
  return -1;
}

int xs_close(struct xs_machine *m) {
  int r = 0;
  if (m->attached > 0) r = stop_all(m);
  release(m);
  return r;
}
