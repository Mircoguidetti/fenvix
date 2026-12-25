/* A module for Icarus (VPI): at the end of time 0 every variable that is still unknown becomes 0, as in Verilator with --x-initial 0. A declaration with a value keeps it.
   gcc -shared -fPIC -I FOLDER_OF_vpi_user.h -o start_from_zero.vpi start_from_zero.c      then: vvp -M ITS_FOLDER -m start_from_zero ... */
#include <stdlib.h>
#include <vpi_user.h>

static void clear(vpiHandle v) {
    int words = (vpi_get(vpiSize, v) + 31) / 32, unknown = 0;
    s_vpi_value now = {.format = vpiVectorVal};
    vpi_get_value(v, &now);
    if (now.format != vpiVectorVal || words < 1) return;
    s_vpi_vecval *known = calloc(words, sizeof *known);
    for (int k = 0; k < words; k++) {
        known[k].aval = now.value.vector[k].aval & ~now.value.vector[k].bval;
        unknown |= now.value.vector[k].bval;
    }
    s_vpi_value next = {.format = vpiVectorVal, .value.vector = known};
    if (unknown) vpi_put_value(v, &next, NULL, vpiNoDelay);
    free(known);
}

static void each(vpiHandle scope, int kind, void (*what)(vpiHandle)) {
    vpiHandle all = vpi_iterate(kind, scope), one;
    if (all) while ((one = vpi_scan(all))) what(one);
}

static void array(vpiHandle a) { each(a, vpiMemoryWord, clear); }

static void scope(vpiHandle s) {
    static const int kinds[] = {vpiReg, vpiIntegerVar, vpiTimeVar};
    if (s && vpi_get(vpiAutomatic, s) == 1) return;   /* its variables exist only during a call */
    for (unsigned k = 0; k < sizeof kinds / sizeof *kinds; k++) each(s, kinds[k], clear);
    each(s, vpiMemory, array);
    each(s, vpiInternalScope, scope);
}

static PLI_INT32 start(p_cb_data d) {
    (void)d;
    each(NULL, vpiModule, scope);
    return 0;
}

/* $fnx_unknown: prints #x if a variable or a wire of the circuit is not known now. From there on what Icarus gives may be only what an x has chosen */
static int found;

static void look(vpiHandle v) {
    int words = (vpi_get(vpiSize, v) + 31) / 32;
    s_vpi_value now = {.format = vpiVectorVal};
    if (found) return;
    vpi_get_value(v, &now);
    if (now.format != vpiVectorVal) return;
    for (int k = 0; k < words; k++) found |= now.value.vector[k].bval != 0;
}

static void elements(vpiHandle a) { if (!found && vpi_get(vpiSize, a) <= 1024) each(a, vpiMemoryWord, look); }

static void inside(vpiHandle s) {
    static const int kinds[] = {vpiReg, vpiIntegerVar, vpiNet};
    if (found || (s && vpi_get(vpiAutomatic, s) == 1)) return;
    for (unsigned k = 0; k < sizeof kinds / sizeof *kinds; k++) each(s, kinds[k], look);
    each(s, vpiMemory, elements);
    each(s, vpiInternalScope, inside);
}

static PLI_INT32 unknown(PLI_BYTE8 *d) {
    (void)d;
    if (!found) {
        each(NULL, vpiModule, inside);
        if (found) vpi_printf("#x\n");
    }
    return 0;
}

static void enter(void) {
    static s_vpi_systf_data task = {.type = vpiSysTask, .tfname = "$fnx_unknown", .calltf = unknown};
    vpi_register_systf(&task);
    static s_vpi_time zero = {.type = vpiSimTime};   /* at the end of time 0: a value put before the simulation starts is lost by some gates */
    s_cb_data d = {.reason = cbReadWriteSynch, .cb_rtn = start, .time = &zero};
    vpi_register_cb(&d);
}

void (*vlog_startup_routines[])(void) = {enter, 0};
