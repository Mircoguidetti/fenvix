"""K0: la logica del banco di PicoRV32 in Python puro, senza cocotb e senza simulatore.

È g0-u0/uvm-pico/tb_base.sv riscritto: stessa memoria, stessi tempi, stessa impronta (FNV-1a a 64 bit). Al fronte k si
danno le uscite del ciclo k; il banco lascia in `resetn`, `pronto` e `dato` gli ingressi del ciclo k+1. Sta da solo
perché così si cronometra anche senza cocotb (k0.py, "puro").
"""
RESET = 8
LIMITE = 1_000_000
USCITA = 0x1000_0000
FINE = 0x1000_0004
ATTESO = {'cicli': 621533, 'accessi': 153693, 'scritture': 11075, 'testo': 'ok\n', 'fine': 3331305460,
          'impronta': '68aff4b0567ced7e'}
_FNV0, _FNV, _M64 = 0xcbf29ce484222325, 0x100000001b3, (1 << 64) - 1


class NessunTrap(Exception):
    pass


def leggi_firmware(file_hex):
    """Il file per $readmemh di prepara_pico.py (parole da 32 bit) nella memoria da 64 KB del banco."""
    m = bytearray(65536)
    for i, riga in enumerate(open(file_hex).read().split()):
        m[4 * i:4 * i + 4] = int(riga, 16).to_bytes(4, 'little')
    return m


class Banco:
    def __init__(self, memoria):
        self.m = memoria
        self.k = self.accessi = self.scritture = self.fine = self.dato = 0
        self.testo = ''
        self.resetn = self.pronto = self.finito = False
        self.impronta = _FNV0
        self.tutto = _FNV0

    def _mescola(self, x):
        h = self.impronta
        for _ in range(4):
            h = ((h ^ (x & 0xFF)) * _FNV) & _M64
            x >>= 8
        self.impronta = h

    def traccia(self, trap, valid, instr, addr, wdata, wstrb):
        """Impronta `tutto` di tb_traccia.sv: tutti i bit delle 6 uscite, a ogni ciclo, reset compreso."""
        h = self.tutto
        for x in (trap << 2 | valid << 1 | instr, wstrb, *addr.to_bytes(4, 'little'), *wdata.to_bytes(4, 'little')):
            h = ((h ^ x) * _FNV) & _M64
        self.tutto = h

    def passo(self, trap, valid):
        """Fronte k con trap e mem_valid del ciclo k. Se torna True c'è un accesso nuovo: va chiamato accesso()."""
        if self.k >= LIMITE:
            raise NessunTrap(f'nessun trap in {LIMITE} cicli; accessi {self.accessi}, scritture {self.scritture}, '
                             f'impronta {self.impronta:016x}')
        nuovo = False
        if self.k >= RESET:
            self._mescola(trap << 1 | valid)
            if trap:
                self.finito = True
            elif self.pronto:
                self.pronto = False
            else:
                nuovo = bool(valid)
        self.k += 1
        self.resetn = self.k >= RESET
        return nuovo

    def accesso(self, addr, wdata, wstrb):
        maschera = sum(0xFF << 8 * b for b in range(4) if wstrb >> b & 1)
        self._mescola(addr)
        self._mescola(wstrb)
        self._mescola(wdata & maschera)
        self.accessi += 1
        self.dato = 0
        if wstrb:
            self.scritture += 1
            if addr == USCITA:
                self.testo += chr(wdata & 0xFF)
            elif addr == FINE:
                self.fine = wdata
            elif addr + 4 <= len(self.m):
                for b in range(4):
                    if wstrb >> b & 1:
                        self.m[addr + b] = wdata >> 8 * b & 0xFF
        elif addr + 4 <= len(self.m):
            self.dato = int.from_bytes(self.m[addr:addr + 4], 'little')
        self.pronto = True

    def esito(self):
        return {'cicli': self.k, 'accessi': self.accessi, 'scritture': self.scritture, 'testo': self.testo,
                'fine': self.fine, 'impronta': f'{self.impronta:016x}'}

    def errori(self):
        e = self.esito()
        return [f'{n} {e[n]!r}, atteso {v!r}' for n, v in ATTESO.items() if e[n] != v]


def ridai(registrate, memoria):
    """Rifà il banco con le uscite registrate da una corsa cocotb: [trap, valid] o [trap, valid, addr, wdata, wstrb]."""
    b = Banco(memoria)
    for u in registrate:
        if b.passo(u[0], u[1]):
            b.accesso(u[2], u[3], u[4])
    return b
