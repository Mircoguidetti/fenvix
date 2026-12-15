"""Banco di prova di PicoRV32 (unico, usato per Verilator e per l'interprete: decisione O1).

Memoria da 64 KiB con il firmware all'indirizzo 0. Risposta al ciclo dopo: se al ciclo k il banco vede
mem_valid=1 (e non ha appena risposto), al ciclo k+1 mette mem_ready=1 e mem_rdata. Scrivere su 0x10000000 stampa
un carattere; scrivere su 0x10000004 chiude la prova con un valore di controllo. Reset (resetn=0) per i primi
RESET cicli.
"""

RESET = 8
USCITA = 0x10000000
FINE = 0x10000004


class BancoPico:
    def __init__(self, firmware: bytes, dimensione=1 << 16):
        self.mem = bytearray(dimensione)
        self.mem[:len(firmware)] = firmware
        self.pronto = 0
        self.dato = 0
        self.testo = ""
        self.fine = None
        self.finito = False
        self.accessi = 0

    def usate(self, k, o):
        """Bit delle uscite che il banco legge davvero al ciclo k con le uscite o (P1): {nome: maschera}.
        Nessuno durante il reset; indirizzo e strobe solo per una richiesta nuova; del dato da scrivere solo i byte
        abilitati da mem_wstrb."""
        if k < RESET:
            return {}
        u = {"trap": 1, "mem_valid": 1}
        if o["mem_valid"] and not self.pronto:
            u["mem_addr"] = 0xFFFFFFFF
            u["mem_wstrb"] = 0xF
            u["mem_wdata"] = sum(0xFF << (8 * b) for b in range(4) if o["mem_wstrb"] >> b & 1)
        return u

    def ingressi(self, k):
        return {"resetn": 0 if k < RESET else 1, "mem_ready": self.pronto, "mem_rdata": self.dato,
                "pcpi_wr": 0, "pcpi_rd": 0, "pcpi_wait": 0, "pcpi_ready": 0, "irq": 0}

    def osserva(self, k, o):
        if k < RESET:
            return
        if o["trap"]:
            self.finito = True
        if self.pronto:
            self.pronto = 0
            return
        if not o["mem_valid"]:
            return
        a, ws = o["mem_addr"], o["mem_wstrb"]
        self.accessi += 1
        if ws:
            if a == USCITA:
                self.testo += chr(o["mem_wdata"] & 0xFF)
            elif a == FINE:
                self.fine = o["mem_wdata"]
            elif a + 4 <= len(self.mem):
                for b in range(4):
                    if ws >> b & 1:
                        self.mem[a + b] = (o["mem_wdata"] >> (8 * b)) & 0xFF
            self.dato = 0
        else:
            self.dato = int.from_bytes(self.mem[a:a + 4], "little") if a + 4 <= len(self.mem) else 0
        self.pronto = 1
