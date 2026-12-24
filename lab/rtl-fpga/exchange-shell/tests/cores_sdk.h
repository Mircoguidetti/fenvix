// The AWS SDK for the "real cores" test, on the simulated FPGAs: exchange_platform.c runs as it is, its register accesses become OCL
// transactions, its waits become clock cycles, its ring files become pages of the simulated memory. Included at the end of real_cores.cpp.
#include <fpga_dma_mem.h>
#include <fpga_mgmt.h>
#include <fpga_pci.h>
#include <linux/magic.h>
#include <sys/vfs.h>
static struct fpga_pci_resource_map sdk_device(int slot, int function) {
  struct fpga_pci_resource_map d; memset(&d, 0, sizeof d); d.bus = (uint8_t)(0x34 + slot); d.func = (uint8_t)function; return d;
}
extern "C" {
int fpga_mgmt_init(void) { return 0; }
int fpga_mgmt_close(void) { return 0; }
int fpga_pci_get_all_slot_specs(struct fpga_slot_spec *spec, int size) {
  for (int s = 0; s < RealCores::now->F && s < size; s++) for (int f = 0; f < 2; f++) spec[s].map[f] = sdk_device(s, f);
  return 0;
}
int fpga_mgmt_describe_local_image(int slot, struct fpga_mgmt_image_info *info, uint32_t) {
  info->status = FPGA_STATUS_LOADED; info->spec.map[FPGA_APP_PF] = sdk_device(slot, 0); return 0;
}
int fpga_pci_attach(int slot, int, int, uint32_t, pci_bar_handle_t *h) { *h = slot; return 0; }
int fpga_pci_detach(pci_bar_handle_t) { return 0; }
int fpga_pci_peek(pci_bar_handle_t h, uint64_t offset, uint32_t *v) { *v = RealCores::now->ocl(h, (uint32_t)offset, false, 0); return 0; }
int fpga_pci_poke(pci_bar_handle_t h, uint64_t offset, uint32_t v) { RealCores::now->ocl(h, (uint32_t)offset, true, v); return 0; }
int fpga_dma_mem_map(int fd, size_t, uint64_t *va, uint64_t *pa) {
  char link[64], path[600]; snprintf(link, sizeof link, "/proc/self/fd/%d", fd);
  ssize_t n = readlink(link, path, sizeof path - 1); if (n < 0) return 1;
  path[n] = 0; const char *name = strrchr(path, '/') + 1; int i = !strcmp(name, "ring-host") ? 8 : atoi(name + 5);
  *va = (uint64_t)(uintptr_t)&RealCores::now->mem.m[(size_t)i * XS_PAGE]; *pa = RealCores::now->mem.base + (uint64_t)i * XS_PAGE;
  memset((void *)(uintptr_t)*va, 0, 4);                        // like the real one
  return 0;
}
int fpga_dma_mem_unmap(uint64_t *va, size_t) { *va = 0; return 0; }
int bench_fstatfs(int, struct statfs *fs) { memset(fs, 0, sizeof *fs); fs->f_type = HUGETLBFS_MAGIC; fs->f_bsize = XS_PAGE; return 0; }
// 4 cycles per microsecond, as in the bench of scambio-pcim
int bench_clock_gettime(clockid_t, struct timespec *t) { uint64_t c = RealCores::now->mem.cycle; t->tv_sec = (time_t)(c / 4000000); t->tv_nsec = (long)(c % 4000000 * 250); return 0; }
int bench_clock_nanosleep(clockid_t, int, const struct timespec *t, struct timespec *) {
  uint64_t until = (uint64_t)t->tv_sec * 4000000 + (uint64_t)t->tv_nsec / 250; while (RealCores::now->mem.cycle < until) RealCores::now->step(); return 0;
}
}
