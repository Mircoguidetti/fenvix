"""Nomi finali del Verilog di firtool (decisione S8g).

firtool cambia nel Verilog i nomi che sono parole riservate di SystemVerilog (per esempio `reg` -> `reg_0`,
`time` -> `time_0`, `small` -> `small_0`), sia per le variabili sia per le istanze. Il nome finale è nell'attributo
`hw.verilogName` dell'uscita `firtool --ir-verilog --mlir-print-op-generic` (strumento non modificato), accanto al
nome originale (`name` per `sv.var`, `instanceName` per `hw.instance`).

Il nome FNX-IR "a/b/c" (dopo --hw-flatten-modules) si traduce dal modulo principale: `a` e `b` sono istanze, `c` è
una variabile (registro) oppure, per una memoria, l'istanza `c_ext` di un modulo che contiene la variabile `Memory`.
Un nome che manca o che compare più volte nello stesso modulo non si traduce (None): il banco lo conta come mancante
e la copertura H5 ferma la prova, così nessun nome va in silenzio sull'oggetto sbagliato (revisore S8g).
"""
import re

_MODULO = re.compile(r'^\s*"hw\.module"\(\) <\{.*?\bsym_name = "([^"]*)"')
_ISTANZA = re.compile(r'"hw\.instance"\(.*?\binstanceName = "([^"]*)", moduleName = @([\w$]+)'
                      r'.*?\bhw\.verilogName = "([^"]*)"')
_VAR = re.compile(r'"sv\.var"\(\) <\{[^}]*?\bname = "([^"]*)"\}> \{[^}]*?\bhw\.verilogName = "([^"]*)"')


class NomiFirtool:
    def __init__(self, testo_generico):
        self.moduli = {}   # modulo -> {"istanze": {nome: [(nome Verilog, modulo figlio)]}, "var": {nome: [nome V]}}
        corrente = None
        for riga in testo_generico.split("\n"):
            m = _MODULO.match(riga)
            if m:
                corrente = self.moduli.setdefault(m.group(1), {"istanze": {}, "var": {}})
                continue
            if corrente is None:
                continue
            m = _ISTANZA.search(riga)
            if m:
                corrente["istanze"].setdefault(m.group(1), []).append((m.group(3), m.group(2)))
                continue
            m = _VAR.search(riga)
            if m:
                corrente["var"].setdefault(m.group(1), []).append(m.group(2))

    def _istanza(self, modulo, nome, filtro=None):
        cand = self.moduli.get(modulo, {}).get("istanze", {}).get(nome, [])
        if filtro is not None:
            cand = [c for c in cand if filtro(c[1])]
        return cand[0] if len(cand) == 1 else None

    def _percorso(self, top, parti):
        """Istanze lungo il percorso: (lista dei nomi Verilog, modulo dell'ultima) o None."""
        modulo, nomi = top, []
        for p in parti:
            c = self._istanza(modulo, p)
            if c is None:
                return None
            nomi.append(c[0])
            modulo = c[1]
        return nomi, modulo

    def registro(self, top, nome_fnx):
        """Nome Verilator ("TOP.<top>.x.y.z") del registro FNX-IR, o None."""
        parti = nome_fnx.split("/")
        r = self._percorso(top, parti[:-1])
        if r is None:
            return None
        nomi, modulo = r
        cand = self.moduli.get(modulo, {}).get("var", {}).get(parti[-1], [])
        if len(cand) != 1:
            return None
        return ".".join(["TOP", top, *nomi, cand[0]])

    def memoria(self, top, nome_fnx):
        """Nome Verilator ("TOP.<top>.x.y.<c>_ext.Memory") della memoria FNX-IR, o None."""
        parti = nome_fnx.split("/")
        r = self._percorso(top, parti[:-1])
        if r is None:
            return None
        nomi, modulo = r
        c = self._istanza(modulo, parti[-1] + "_ext",
                          lambda figlio: len(self.moduli.get(figlio, {}).get("var", {}).get("Memory", [])) == 1)
        if c is None:
            return None
        return ".".join(["TOP", top, *nomi, c[0], "Memory"])


def leggi(file_fir, file_annotazioni=None, ignora_sconosciute=False):
    """Chiama firtool con le stesse opzioni del Verilog dato a Verilator, più --ir-verilog in forma generica."""
    import converti
    testo = converti._esegui([converti._strumento("firtool"), file_fir,
                              *converti.opzioni_annotazioni(file_annotazioni, ignora_sconosciute),
                              "--lowering-options=disallowPackedArrays", "--ir-verilog",
                              "--mlir-print-op-generic"])
    return NomiFirtool(testo)
