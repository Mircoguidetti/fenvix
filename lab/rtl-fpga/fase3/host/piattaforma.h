/* Copia della fase 3 (P9) di lab/rtl-fpga/fase3a/misura/piattaforma.h, con in più pf_apri_n e pf_scegli.
 * Livello piattaforma della misura della fase 3a: tutto quello che misura.c chiede alla macchina.
 * Due versioni: piattaforma_vera.c (SDK AWS, sulla f2.6xlarge) e piattaforma_finta.cpp (il generatore di AWS in
 * Verilator con una memoria host finta, su questa macchina). Ogni funzione torna 0 se va bene, altro se no. */
#ifndef PIATTAFORMA_H
#define PIATTAFORMA_H
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

#define BUFFER_BYTE (2u * 1024 * 1024)   /* una pagina grande, allineata a 2 MiB */

struct metriche {               /* contatori della shell (fpga-describe-local-image -M) */
  uint64_t pcim_scritture, pcim_letture;
  uint64_t errori_intervallo, errori_protocollo;
};

int  pf_apri(void);
/* fase 3 (P9): più FPGA in un processo. pf_apri_n(n) apre n FPGA (pf_apri() = pf_apri_n(1)); pf_scegli(f) dice a
 * quale FPGA vanno le chiamate dopo (0 .. n-1). */
int  pf_apri_n(int n);
int  pf_scegli(int f);
void pf_chiudi(void);
const char *pf_nome(void);
int  pf_ocl_scrivi(uint32_t off, uint32_t v);
int  pf_ocl_leggi(uint32_t off, uint32_t *v);
/* BAR4: memoria della scheda vista dall'host (scrittura a raffica con write combining, lettura a 32 bit) */
int  pf_bar4_scrivi(uint64_t off, const void *dati, size_t n);
int  pf_bar4_leggi32(uint64_t off, uint32_t *v);
/* buffer host per il generatore: indirizzo per il programma e indirizzo fisico per la scheda */
int  pf_buffer(volatile uint8_t **va, uint64_t *pa);
/* DMA del driver XDMA: verso 0 = host -> scheda, 1 = scheda -> host. Torna 2 se il driver non c'è. */
int  pf_dma(int verso, void *dati, size_t n, uint64_t off_scheda);
int  pf_metriche(struct metriche *m);
/* orologio dell'host in ns (nella finta: tempo simulato) */
uint64_t pf_ns(void);
/* da chiamare in ogni giro di attesa attiva (nella finta fa andare avanti la simulazione) */
void pf_rilassa(void);

#ifdef __cplusplus
}
#endif
#endif
