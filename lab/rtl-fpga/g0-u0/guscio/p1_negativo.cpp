// P1, controllo negativo: una libreria DPI che chiama una funzione di Verilator (Verilated::threadContextp()->time()).
// `nm -D --undefined-only` su questa libreria DEVE trovare simboli di Verilator: così si vede che il controllo di P1
// sul guscio (0 simboli) distingue i due casi.
#include "svdpi.h"
#include "verilated.h"
extern "C" double p1_negativo_tempo() { return Verilated::threadContextp()->time(); }
