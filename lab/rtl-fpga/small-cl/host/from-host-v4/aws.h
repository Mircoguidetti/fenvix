/* The few calls to the AWS SDK and to the system that src/cl.c needs. Each gives 0 if it went well. */
#ifndef FNX_V4_AWS_H
#define FNX_V4_AWS_H
#include <stddef.h>
#include <stdint.h>

struct board { int bar, to_card, from_card; };           /* handle of BAR0, files of the DMA; -1: not open */
#define NO_BOARD (struct board){-1, -1, -1}
const char *aws_attach(struct board *b, int slot);       /* NULL, or what went wrong; to be detached all the same */
void aws_detach(struct board *b);
int aws_poke(const struct board *b, uint32_t offset, uint32_t v);
int aws_peek(const struct board *b, uint32_t offset, uint32_t *v);
int aws_dma_write(const struct board *b, uint64_t address, const void *data, size_t bytes);
int aws_dma_read(const struct board *b, uint64_t address, void *data, size_t bytes);
uint64_t aws_now(void);                                  /* nanoseconds */
void aws_relax(void);
#endif
