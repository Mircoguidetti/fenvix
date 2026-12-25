/* What a test may do inside the library, and a user may not. */
#include "../src/internal.h"

/* the numbers of the runs go on by one: before a jump nothing of an old run may be on its way, or it could look like one of the next */
int v4_test_run_number(fnx_v4 *v, uint16_t run) {
  char err[FNX_TEXT] = "";
  int e;
  v->err = err;
  e = v4_drain(v);
  v->run = run;
  return e;
}
uint16_t v4_test_run_of(fnx_v4 *v) { return v->run; }
