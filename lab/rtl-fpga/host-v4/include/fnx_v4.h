/* The host program of the v4 core: it loads a compiled ISA v4 program (V = 1) in 1-8 FPGAs and runs it. It is a backend of the library
 * in runtime-host/, which has the names, the snapshots and the test bench. Order of use:
 *
 *   fnx_cl_open(&cl, ...), fnx_cl_port(cl, &port)       the real CL (fnx_cl.h), or another port (fnx_port.h). FIRST of all: it locks in RAM all
 *                                                       the memory of the process
 *   fnx_v4_open(&v, &port, ...)
 *   fnx_v4_backend(v, &backend)
 *   fnxrt_open(&rt, "program", &backend), fnxrt_load(rt), fnxrt_run(rt, ...), ..., fnxrt_close(rt)
 *   fnx_v4_close(v), fnx_cl_close(cl, ...)
 *
 * One program at a time. To change program: fnxrt_close, then fnxrt_open with the same backend. */
#ifndef FNX_V4_H
#define FNX_V4_H
#include "fnx_port.h"
#ifdef __cplusplus
extern "C" {
#endif

typedef struct fnx_v4 fnx_v4;
typedef struct {                /* 0 = the default */
  uint64_t wait_ns;             /* a run in which nothing moves for twice as long is an error (FNXRT_ETIMEOUT): once may be a pause of
                                 * this process. Default 2 s; the time spent in the functions of the bench does not count */
  uint64_t poll_ns;             /* least time between two looks at the registers during a run. Default 20 us */
} fnx_v4_options;

/* `port` is copied; `o` may be NULL. FNXRT_EMEMORY if there is no memory: then *v is NULL */
int fnx_v4_open(fnx_v4 **v, const fnx_port *port, const fnx_v4_options *o);
void fnx_v4_backend(fnx_v4 *v, fnx_backend *b);
void fnx_v4_close(fnx_v4 *v);
#ifdef __cplusplus
}
#endif
#endif
