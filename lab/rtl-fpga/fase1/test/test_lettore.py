"""Test del lettore stretto del testo FNX-IR (fnx.leggi_testo): ogni testo fuori dal contratto deve dare ErroreFnx,
mai essere accettato in silenzio (contratto docs/rtl-fpga/contratti/FNX-IR.md §2; rapporto gstack 16).
Uso: python3 -I test/test_lettore.py
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "fnxir"))
from fnx import ErroreFnx, leggi_testo  # noqa: E402

BUONO = ("fnxir 0\nmodulo X\nclock clk\nin %0 a 4\nreg %1 r 4 0\nmem %2 m 4 2 m\n%3 = const 1 #1\n"
         "%4 = const 1 #0\nnext %1 %0\nmemw %2 %3 %4 %0\nout o %1\n")


def cambia(vecchio, nuovo):
    assert vecchio in BUONO, vecchio
    return BUONO.replace(vecchio, nuovo, 1)


CASI = [
    ("senza_intestazione", BUONO.replace("fnxir 0\n", "", 1), "prima riga"),
    ("intestazione_ripetuta", cambia("modulo X\n", "modulo X\nfnxir 0\n"), "fnxir"),
    ("modulo_ripetuto", cambia("clock clk\n", "modulo Y\nclock clk\n"), "ripetuta"),
    ("modulo_mancante", cambia("modulo X\n", ""), "modulo"),
    ("clock_ripetuto", cambia("in %0", "clock altro\nin %0"), "ripetuta"),
    ("clock_dopo_le_dichiarazioni", cambia("clock clk\nin %0 a 4\n", "in %0 a 4\nclock clk\n"), "fuori ordine"),
    ("senza_clock_con_stato", cambia("clock clk\n", ""), "clock"),
    ("ingresso_col_nome_del_clock", cambia("in %0 a 4", "in %0 clk 4"), "clock"),
    ("id_ripetuto", cambia("reg %1", "reg %0"), "due volte"),
    ("id_non_definito", cambia("next %1 %0", "next %1 %9"), "non definito"),
    ("valore_iniziale_fuori_misura", cambia("reg %1 r 4 0", "reg %1 r 4 16"), "fuori da"),
    ("larghezza_zero", cambia("in %0 a 4", "in %0 a 0"), "larghezza"),
    ("registro_senza_next", cambia("next %1 %0\n", ""), "senza 'next'"),
    ("campo_in_piu", cambia("reg %1 r 4 0", "reg %1 r 4 0 extra"), "sconosciuto"),
    ("numero_non_cifra", cambia("reg %1 r 4 0", "reg %1 r 4 -1"), "numero"),
    ("operazione_dopo_next", cambia("out o %1\n", "out o %1\n%5 = const 1 #0\n"), "fuori ordine"),
    ("dichiarazione_dopo_operazione", cambia("next %1", "in %5 b 1\nnext %1"), "fuori ordine"),
    ("uscita_ripetuta", cambia("out o %1\n", "out o %1\nout o %0\n"), "ripetuto"),
    ("nome_di_stato_ripetuto", cambia("mem %2 m 4 2 m", "mem %2 r 4 2 m"), "ripetuto"),
    ("interi_sbagliati", cambia("%3 = const 1 #1", "%3 = const 1 #1 #2"), "interi"),
    ("cifra_non_ascii", cambia("reg %1 r 4 0", "reg %1 r \u0664 0"), "numero"),
    ("id_con_cifra_non_ascii", cambia("next %1 %0", "next %1 %\u0660"), "%ID"),
    ("riga_sconosciuta", cambia("out o %1\n", "out o %1\nboh\n"), "non riconosciuta"),
]


def main():
    falliti = 0
    try:
        leggi_testo(BUONO)
        print("ok       testo_buono: accettato")
    except ErroreFnx as e:
        print(f"FALLITO  testo_buono: rifiutato: {e}")
        falliti += 1
    for nome, testo, atteso in CASI:
        try:
            leggi_testo(testo)
            print(f"FALLITO  {nome}: accettato, doveva essere rifiutato")
            falliti += 1
        except ErroreFnx as e:
            if atteso in str(e):
                print(f"ok       {nome}: {str(e)[:120]}")
            else:
                print(f"FALLITO  {nome}: errore diverso da {atteso!r}: {e}")
                falliti += 1
    print(f"{len(CASI) + 1 - falliti} su {len(CASI) + 1} casi con l'esito atteso")
    return 1 if falliti else 0


if __name__ == "__main__":
    sys.exit(main())
