"""K0: the logic of the PicoRV32 bench in pure Python, without cocotb and without a simulator.

It is g0-u0/uvm-pico/tb_base.sv rewritten: same memory, same timing, same fingerprint (64-bit FNV-1a). At edge k you give
the outputs of cycle k; the bench leaves the inputs of cycle k+1 in `resetn`, `ready` and `data`. It stands alone because
this way it can be timed without cocotb too (k0.py, "pure").
"""
RESET = 8
LIMIT = 1_000_000
OUTPUT = 0x1000_0000
END = 0x1000_0004
EXPECTED = {'cycles': 621533, 'accesses': 153693, 'writes': 11075, 'text': 'ok\n', 'end': 3331305460,
            'fingerprint': '68aff4b0567ced7e'}
_FNV0, _FNV, _M64 = 0xcbf29ce484222325, 0x100000001b3, (1 << 64) - 1


class NoTrap(Exception):
    pass


def read_firmware(hex_file):
    """The $readmemh file of prepara_pico.py (32-bit words) into the 64 KB memory of the bench."""
    m = bytearray(65536)
    for i, line in enumerate(open(hex_file).read().split()):
        m[4 * i:4 * i + 4] = int(line, 16).to_bytes(4, 'little')
    return m


class Bench:
    def __init__(self, memory):
        self.m = memory
        self.k = self.accesses = self.writes = self.end = self.data = 0
        self.text = ''
        self.resetn = self.ready = self.finished = False
        self.fingerprint = _FNV0
        self.all_bits = _FNV0

    def _mix(self, x):
        h = self.fingerprint
        for _ in range(4):
            h = ((h ^ (x & 0xFF)) * _FNV) & _M64
            x >>= 8
        self.fingerprint = h

    def trace(self, trap, valid, instr, addr, wdata, wstrb):
        """Fingerprint `tutto` of tb_traccia.sv: all the bits of the 6 outputs, at every cycle, reset included."""
        h = self.all_bits
        for x in (trap << 2 | valid << 1 | instr, wstrb, *addr.to_bytes(4, 'little'), *wdata.to_bytes(4, 'little')):
            h = ((h ^ x) * _FNV) & _M64
        self.all_bits = h

    def step(self, trap, valid):
        """Edge k with trap and mem_valid of cycle k. If it returns True there is a new access: call access()."""
        if self.k >= LIMIT:
            raise NoTrap(f'no trap in {LIMIT} cycles; accesses {self.accesses}, writes {self.writes}, '
                         f'fingerprint {self.fingerprint:016x}')
        new = False
        if self.k >= RESET:
            self._mix(trap << 1 | valid)
            if trap:
                self.finished = True
            elif self.ready:
                self.ready = False
            else:
                new = bool(valid)
        self.k += 1
        self.resetn = self.k >= RESET
        return new

    def access(self, addr, wdata, wstrb):
        mask = sum(0xFF << 8 * b for b in range(4) if wstrb >> b & 1)
        self._mix(addr)
        self._mix(wstrb)
        self._mix(wdata & mask)
        self.accesses += 1
        self.data = 0
        if wstrb:
            self.writes += 1
            if addr == OUTPUT:
                self.text += chr(wdata & 0xFF)
            elif addr == END:
                self.end = wdata
            elif addr + 4 <= len(self.m):
                for b in range(4):
                    if wstrb >> b & 1:
                        self.m[addr + b] = wdata >> 8 * b & 0xFF
        elif addr + 4 <= len(self.m):
            self.data = int.from_bytes(self.m[addr:addr + 4], 'little')
        self.ready = True

    def outcome(self):
        return {'cycles': self.k, 'accesses': self.accesses, 'writes': self.writes, 'text': self.text,
                'end': self.end, 'fingerprint': f'{self.fingerprint:016x}'}

    def errors(self):
        e = self.outcome()
        return [f'{n} {e[n]!r}, expected {v!r}' for n, v in EXPECTED.items() if e[n] != v]


def replay(recorded, memory):
    """Redoes the bench with the outputs recorded in a cocotb run: [trap, valid] or [trap, valid, addr, wdata, wstrb]."""
    b = Bench(memory)
    for u in recorded:
        if b.step(u[0], u[1]):
            b.access(u[2], u[3], u[4])
    return b
