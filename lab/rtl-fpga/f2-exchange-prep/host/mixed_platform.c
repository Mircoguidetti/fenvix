/* See mixed_platform.h. */
#define _GNU_SOURCE
#include "mixed_platform.h"

#include <errno.h>
#include <fcntl.h>
#include <fpga_dma_mem.h>
#include <linux/magic.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/vfs.h>
#include <unistd.h>

static int fail(struct mx_machine *m, const char *format, ...) __attribute__((format(printf, 2, 3)));
static int fail(struct mx_machine *m, const char *format, ...) {
  va_list v;
  va_start(v, format);
  vsnprintf(m->error, sizeof m->error, format, v);
  va_end(v);
  return -1;
}

/* ------------------------------------------------------------------ the three functions fnxs_host needs */
static uint32_t read_register(void *ctx, int fpga, unsigned reg) {
  struct mx_machine *m = (struct mx_machine *)ctx;
  if (fpga == m->real) return m->xs.host.p.read(m->xs.host.p.ctx, 0, reg);
  return peers_read(&m->peers, fpga, reg);
}
static void write_register(void *ctx, int fpga, unsigned reg, uint32_t v) {
  struct mx_machine *m = (struct mx_machine *)ctx;
  if (fpga == m->real) m->xs.host.p.write(m->xs.host.p.ctx, 0, reg, v);
  else peers_write(&m->peers, fpga, reg, v);
}
static void wait_us(void *ctx, unsigned us) {
  struct mx_machine *m = (struct mx_machine *)ctx;
  m->xs.host.p.wait_us(m->xs.host.p.ctx, us);
}

/* ------------------------------------------------------------------ the page of a fake */
/* `fake-1`, `fake-2`... in the order of the fakes, not with their numbers: whoever is the real one, the machine needs the same pages, at most 9
 * with the two of xs_open, as many as prepare_machine.sh reserves. Mapping writes in the page: the real FPGA is off, xs_open has seen to it. */
static int map_page(struct mx_machine *m, const char *dir, int fpga, int file) {
  char path[512];
  struct statfs fs;
  struct stat st;
  uint64_t pa = 0;
  int r;
  snprintf(path, sizeof path, "%s/fake-%d", dir, file);
  int fd = m->fake_fd[fpga] = open(path, O_RDWR | O_CREAT | O_CLOEXEC, 0600);
  if (fd < 0) return fail(m, "cannot open %s: %s", path, strerror(errno));
  if (fstatfs(fd, &fs) != 0 || fs.f_type != HUGETLBFS_MAGIC || fs.f_bsize != XS_PAGE) return fail(m, "%s is not on a hugetlbfs with 2 MiB pages: run prepare_machine.sh", path);
  if (fstat(fd, &st) != 0) return fail(m, "%s: %s", path, strerror(errno));
  if (st.st_size == 0 && ftruncate(fd, XS_PAGE) != 0) return fail(m, "cannot size %s: %s", path, strerror(errno));
  if (st.st_size != 0 && st.st_size != XS_PAGE) return fail(m, "%s is %lld bytes long, not one page", path, (long long)st.st_size);
  if ((r = fpga_dma_mem_map(fd, XS_PAGE, &m->fake_va[fpga], &pa)) != 0) {
    m->fake_va[fpga] = 0;
    return fail(m, "cannot map %s: error %d (no free huge page, or no permission)", path, r);
  }
  if (pa == 0 || pa % XS_PAGE != 0) return fail(m, "%s: physical address 0x%llx is not usable (root is needed)", path, (unsigned long long)pa);
  m->host.virt[fpga] = (uint8_t *)(uintptr_t)m->fake_va[fpga];
  m->host.phys[fpga] = pa;
  return 0;
}

/* ------------------------------------------------------------------ open and close */
static void release_fakes(struct mx_machine *m) {
  for (int i = 0; i < 8; i++) {
    if (m->fake_va[i]) (void)fpga_dma_mem_unmap(&m->fake_va[i], XS_PAGE);
    if (m->fake_fd[i] >= 0) close(m->fake_fd[i]);
    m->fake_va[i] = 0; m->fake_fd[i] = -1;
  }
  memset(&m->host, 0, sizeof m->host);         /* n = 0: fnxs_turn_on refuses to start on a closed machine */
  peers_init(&m->peers);
}

static int open_fakes(struct mx_machine *m, const struct mx_config *c) {
  const char *dir = c->xs.ring_dir ? c->xs.ring_dir : XS_RING_DIR;
  int file = 0;
  m->host.virt[m->real] = m->xs.host.virt[0]; m->host.phys[m->real] = m->xs.host.phys[0];
  m->host.virt[FNXS_HOST] = m->xs.host.virt[FNXS_HOST]; m->host.phys[FNXS_HOST] = m->xs.host.phys[FNXS_HOST];
  for (int i = 0; i < c->participants; i++) if (i != m->real) {
    if (map_page(m, dir, i, ++file)) return -1;
    peers_add(&m->peers, i);
  }
  for (int i = 0; i <= FNXS_HOST; i++) {
    if (!m->host.virt[i]) continue;
    for (int j = 0; j < i; j++) if (m->host.virt[j] && m->host.phys[j] == m->host.phys[i]) return fail(m, "readers %d and %d have the same physical page", j, i);
    if (peers_region(&m->peers, m->host.phys[i], m->host.virt[i], XS_PAGE)) return fail(m, "too many regions");
  }
  m->host.p.ctx = m;
  m->host.p.read = read_register;
  m->host.p.write = write_register;
  m->host.p.wait_us = wait_us;
  m->host.n = m->host.all = c->participants;
  m->host.a = m->xs.host.a;
  return 0;
}

int mx_open(struct mx_machine *m, const struct mx_config *c) {
  struct xs_config one = c->xs;
  memset(m, 0, sizeof *m);
  for (int i = 0; i < 8; i++) m->fake_fd[i] = -1;
  m->real = c->real;
  if (c->participants < 2 || c->participants > 8 || c->real < 0 || c->real >= c->participants)
    return fail(m, "bad configuration: %d participants, the real one is %d", c->participants, c->real);
  one.fpgas = 1;
  if (xs_open(&m->xs, &one)) return fail(m, "%s", m->xs.error);
  if (m->xs.host.all != 1) (void)fail(m, "%d FPGAs have the exchange: the fakes are for a machine with one", m->xs.host.all);
  else if (open_fakes(m, c) == 0) return 0;
  (void)xs_close(&m->xs);
  release_fakes(m);
  return -1;
}

int mx_close(struct mx_machine *m) {
  int r = xs_close(&m->xs);                    /* first: until it is off, the real one writes in the pages of the fakes */
  if (r) (void)fail(m, "%s", m->xs.error);
  release_fakes(m);
  return r;
}
