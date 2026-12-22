/* Copia della fase 3 (P9) di lab/rtl-fpga/fase3a/misura/piattaforma_vera.c, cambiata solo per avere più FPGA in un
 * processo: pf_apri_n(n) apre gli slot FNX_SLOT .. FNX_SLOT + n - 1, pf_scegli(f) dice a quale vanno le chiamate
 * dopo. La versione della 3a è stata usata sulla F2 vera il 21/12; questa copia cambiata NON è provata sulla F2.
 *
 * Piattaforma vera della fase 3a: la f2.6xlarge con l'immagine pubblica di AWS, attraverso l'SDK di AWS
 * (aws/aws-fpga ramo f2, commit c0671419, sdk/userspace) usato così com'è.
 * Gira da root (il buffer legge /proc/self/pagemap) con le pagine grandi già riservate (sulla_macchina.sh).
 * Variabili d'ambiente: FNX_SLOT (predefinito 0); FNX_CLI (percorso di fpga-describe-local-image). */
#define _GNU_SOURCE
#include "piattaforma.h"
#include <fpga_dma_mem.h>
#include <fpga_mgmt.h>
#include <fpga_pci.h>
#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define MAXF 8
static int SLOT0 = 0, NF = 0, cur = 0;
static pci_bar_handle_t ocl_[MAXF], bar4_[MAXF];
static int fd_h2c_[MAXF], fd_c2h_[MAXF];
static uint64_t buf_va = 0, buf_pa = 0;
#define SLOT (SLOT0 + cur)
#define ocl ocl_[cur]
#define bar4 bar4_[cur]
#define fd_h2c fd_h2c_[cur]
#define fd_c2h fd_c2h_[cur]

int pf_scegli(int f) {
  if (f < 0 || f >= NF) return 1;
  cur = f;
  return 0;
}

int pf_apri(void) { return pf_apri_n(1); }

static int apri_uno(void);
int pf_apri_n(int n) {
  if (n < 1 || n > MAXF) return 1;
  if (getenv("FNX_SLOT")) SLOT0 = atoi(getenv("FNX_SLOT"));
  if (fpga_mgmt_init()) { fprintf(stderr, "fpga_mgmt_init fallita\n"); return 1; }
  for (int f = 0; f < MAXF; f++) {
    ocl_[f] = PCI_BAR_HANDLE_INIT; bar4_[f] = PCI_BAR_HANDLE_INIT; fd_h2c_[f] = -1; fd_c2h_[f] = -1;
  }
  NF = n;
  for (cur = 0; cur < n; cur++) if (apri_uno()) return 1;
  cur = 0;
  return 0;
}

static int apri_uno(void) {
  if (fpga_pci_attach(SLOT, FPGA_APP_PF, APP_PF_BAR0, 0, &ocl)) { fprintf(stderr, "attach BAR0 (OCL) fallito\n"); return 1; }
  if (fpga_pci_attach(SLOT, FPGA_APP_PF, APP_PF_BAR4, BURST_CAPABLE, &bar4)) {
    fprintf(stderr, "attach BAR4 fallito: M6 non avrà BAR4\n"); bar4 = PCI_BAR_HANDLE_INIT;
  }
  char n[64];
  snprintf(n, sizeof n, "/dev/xdma%d_h2c_0", SLOT); fd_h2c = open(n, O_RDWR);
  snprintf(n, sizeof n, "/dev/xdma%d_c2h_0", SLOT); fd_c2h = open(n, O_RDWR);
  return 0;
}

void pf_chiudi(void) {
  for (cur = 0; cur < NF; cur++) {
    if (ocl != PCI_BAR_HANDLE_INIT) fpga_pci_detach(ocl);
    if (bar4 != PCI_BAR_HANDLE_INIT) fpga_pci_detach(bar4);
    if (fd_h2c >= 0) close(fd_h2c);
    if (fd_c2h >= 0) close(fd_c2h);
  }
  cur = 0; NF = 0;
  if (buf_va) fpga_dma_mem_unmap(&buf_va, BUFFER_BYTE);
  fpga_mgmt_close();
}

const char *pf_nome(void) { return "vera (SDK AWS, f2)"; }
int pf_ocl_scrivi(uint32_t off, uint32_t v) { return fpga_pci_poke(ocl, off, v); }
int pf_ocl_leggi(uint32_t off, uint32_t *v) { return fpga_pci_peek(ocl, off, v); }

int pf_bar4_scrivi(uint64_t off, const void *dati, size_t n) {
  if (bar4 == PCI_BAR_HANDLE_INIT || n % 4) return 1;
  uint32_t tmp[1024];
  if (n > sizeof tmp) return 1;
  memcpy(tmp, dati, n);                       /* l'SDK vuole un uint32_t* non const */
  int rc = fpga_pci_write_burst(bar4, off, tmp, n / 4);
  __builtin_ia32_sfence();                    /* BAR4 è write combining: le scritture escono dai buffer della CPU */
  return rc;
}
int pf_bar4_leggi32(uint64_t off, uint32_t *v) {
  if (bar4 == PCI_BAR_HANDLE_INIT) return 1;
  __builtin_ia32_sfence();                    /* nessuna scrittura write combining resta indietro rispetto alla lettura */
  return fpga_pci_peek(bar4, off, v);
}

int pf_buffer(volatile uint8_t **va, uint64_t *pa) {
  if (!buf_va && fpga_dma_mem_map_huge(&buf_va, &buf_pa)) return 1;   /* 2 MiB, pagina grande (fpga_dma_mem.c r. 117-131) */
  memset((void *)buf_va, 0, BUFFER_BYTE);
  *va = (volatile uint8_t *)buf_va; *pa = buf_pa;
  return 0;
}

int pf_dma(int verso, void *dati, size_t n, uint64_t off_scheda) {
  int fd = verso ? fd_c2h : fd_h2c;
  if (fd < 0) return 2;
  size_t fatto = 0;
  while (fatto < n) {
    ssize_t k = verso ? pread(fd, (char *)dati + fatto, n - fatto, (off_t)(off_scheda + fatto))
                      : pwrite(fd, (const char *)dati + fatto, n - fatto, (off_t)(off_scheda + fatto));
    if (k < 0 && errno == EINTR) continue;
    if (k <= 0) return 1;
    fatto += (size_t)k;
  }
  return 0;
}

/* contatori della shell: righe "pcim-...=" di fpga-describe-local-image -M (fpga_local_cmd.c r. 177-184) */
int pf_metriche(struct metriche *m) {
  const char *cli = getenv("FNX_CLI") ? getenv("FNX_CLI") : "fpga-describe-local-image";
  char cmd[512], riga[256];
  snprintf(cmd, sizeof cmd, "%s -S %d -M 2>/dev/null", cli, SLOT);
  FILE *p = popen(cmd, "r");
  if (!p) return 1;
  int visti = 0;
  memset(m, 0, sizeof *m);
  while (fgets(riga, sizeof riga, p)) {
    uint64_t v;
    if (sscanf(riga, "pcim-write-count=%" SCNu64, &v) == 1) { m->pcim_scritture = v; visti++; }
    else if (sscanf(riga, "pcim-read-count=%" SCNu64, &v) == 1) { m->pcim_letture = v; visti++; }
    else if (sscanf(riga, "pcim-range-error-count=%" SCNu64, &v) == 1) { m->errori_intervallo = v; visti++; }
    else if (sscanf(riga, "pcim-axi-protocol-error-count=%" SCNu64, &v) == 1) { m->errori_protocollo = v; visti++; }
  }
  int rc = pclose(p);
  return (rc != 0 || visti != 4) ? 1 : 0;
}

uint64_t pf_ns(void) {
  struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t);
  return (uint64_t)t.tv_sec * 1000000000ull + (uint64_t)t.tv_nsec;
}
void pf_rilassa(void) { __builtin_ia32_pause(); }
