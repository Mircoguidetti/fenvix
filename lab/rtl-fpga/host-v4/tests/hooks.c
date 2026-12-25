/* What a test may do inside the library, and a user may not. */
#include "../src/internal.h"

/* the numbers of the runs go on by one: before a jump nothing of an old run may be on its way, or it could look like one of the next.
 * The FPGAs too must have the new number: one that has not started yet throws away a batch of a run that is not newer than its own */
int v4_test_run_number(fnx_v4 *v, uint16_t run) {
  char err[FNX_TEXT] = "";
  int e;
  v->err = err;
  e = v4_drain(v);
  v->run = run;
  for (uint32_t f = 0; !e && f < v->p.F; f++) {
    const uint64_t x = run;
    e = v->port.write(v->port.x, f, V4_MACHINE(V4_Z_REG, V4_R_RUN), &x, 1, err);
  }
  return e;
}
uint16_t v4_test_run_of(fnx_v4 *v) { return v->run; }
