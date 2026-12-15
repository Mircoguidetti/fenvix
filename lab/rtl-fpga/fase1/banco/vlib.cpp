// Libreria nostra attorno a un modello Verilator NON modificato (decisione O1 del progetto della fase 1).
// Espone 6 funzioni C usate da Python con ctypes. Tutti i valori passano come stringhe esadecimali (qualsiasi
// larghezza). Lo stato (registri e memorie) si legge con VPI: il modello è compilato con --vpi --public-flat-rw.
// Compilazione: vedi verilator.py (VTOP_H e VTOP sono il file e la classe generati da Verilator).
#include VTOP_H
#include "verilated.h"
#include "verilated_vpi.h"
#include <cstring>
#include <string>
#include <vector>

static VerilatedContext* g_ctx = nullptr;
static VTOP* g_top = nullptr;
static std::string g_buf;

extern "C" {

// rand_reset: valore dei registri non inizializzati quando il modello è compilato con --x-initial unique
// (0 = tutti 0, 1 = tutti 1, 2 = casuale): serve alla decisione P1 per trovare i bit che dipendono da X.
int vl_crea(int rand_reset) {
    g_ctx = new VerilatedContext;
    g_ctx->randReset(rand_reset);
    g_top = new VTOP{g_ctx};
    return 0;
}

static vpiHandle trova(const char* nome) {
    return vpi_handle_by_name(const_cast<PLI_BYTE8*>(nome), nullptr);
}

// Imposta un segnale (ingresso) dal suo nome completo VPI, valore esadecimale.
int vl_imposta(const char* nome, const char* hex) {
    vpiHandle h = trova(nome);
    if (!h) return -1;
    s_vpi_value v;
    v.format = vpiHexStrVal;
    v.value.str = const_cast<PLI_BYTE8*>(hex);
    vpi_put_value(h, &v, nullptr, vpiNoDelay);
    vpi_release_handle(h);
    return 0;
}

void vl_valuta() { g_top->eval(); }

// Porte del modulo: il codice che le legge e scrive è generato da verilator.py (porte.inc), perché Verilator copia le
// porte dalla radice del modello a ogni eval e quindi una scrittura VPI sulla copia interna andrebbe persa.
// Valori come parole da 32 bit, la meno significativa per prima.
#include "porte.inc"

// Legge un segnale dal suo nome completo; ritorna la stringa esadecimale (valida fino alla prossima chiamata).
const char* vl_leggi(const char* nome) {
    vpiHandle h = trova(nome);
    if (!h) return nullptr;
    s_vpi_value v;
    v.format = vpiHexStrVal;
    vpi_get_value(h, &v);
    g_buf = v.value.str;
    vpi_release_handle(h);
    return g_buf.c_str();
}

static int intero(vpiHandle h, PLI_INT32 prop) {
    vpiHandle r = vpi_handle(prop, h);
    if (!r) return 0;
    s_vpi_value v;
    v.format = vpiIntVal;
    vpi_get_value(r, &v);
    vpi_release_handle(r);
    return v.value.integer;
}

static std::string esadecimale(vpiHandle h) {
    s_vpi_value v;
    v.format = vpiHexStrVal;
    vpi_get_value(h, &v);
    return v.value.str;
}

static void scorri(vpiHandle modulo, std::string& out) {
    // vpiReg su uno scope dà tutte le variabili; gli array non compressi hanno tipo vpiRegArray
    if (vpiHandle it = vpi_iterate(vpiReg, modulo)) {
        while (vpiHandle h = vpi_scan(it)) {
            const std::string nome = vpi_get_str(vpiFullName, h);
            if (vpi_get(vpiType, h) == vpiRegArray) {
                // memoria: "M nome sinistra destra indice:hex ..." (intervallo della prima dimensione non compressa)
                int sx = 0, dx = 0;
                if (vpiHandle ir = vpi_iterate(vpiRange, h)) {
                    if (vpiHandle r = vpi_scan(ir)) {
                        sx = intero(r, vpiLeftRange);
                        dx = intero(r, vpiRightRange);
                        vpi_release_handle(r);
                        vpi_release_handle(ir);
                    }
                }
                out += "M " + nome + " " + std::to_string(sx) + " " + std::to_string(dx);
                if (vpiHandle iw = vpi_iterate(vpiReg, h)) {
                    while (vpiHandle w = vpi_scan(iw)) {
                        out += " " + std::to_string(intero(w, vpiIndex)) + ":" + esadecimale(w);
                        vpi_release_handle(w);
                    }
                }
                out += "\n";
            } else {
                out += "R " + nome + " " + esadecimale(h) + "\n";
            }
            vpi_release_handle(h);
        }
    }
    if (vpiHandle it = vpi_iterate(vpiModule, modulo)) {
        while (vpiHandle h = vpi_scan(it)) {
            scorri(h, out);
            vpi_release_handle(h);
        }
    }
}

// Tutto lo stato visibile: righe "R nome hex" e "M nome sinistra destra hex hex ...".
const char* vl_stato() {
    g_buf.clear();
    if (vpiHandle it = vpi_iterate(vpiModule, nullptr)) {
        while (vpiHandle h = vpi_scan(it)) {
            scorri(h, g_buf);
            vpi_release_handle(h);
        }
    }
    return g_buf.c_str();
}

void vl_chiudi() {
    if (g_top) g_top->final();
    delete g_top;
    delete g_ctx;
    g_top = nullptr;
    g_ctx = nullptr;
}
}
