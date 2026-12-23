"""K1: which bits of PicoRV32 the tests look at. Pure Python, used by the cocotb tests and by the judge in k1.py."""
FNV_START, FNV_PRIME, MASK64 = 0xcbf29ce484222325, 0x100000001b3, (1 << 64) - 1
# Every output of the chip belongs to exactly one fingerprint (FNV-1a, 64 bit, all bits, every cycle, reset included).
# A fingerprint is a list of items: one output, little endian, or several one-bit outputs packed in a byte, first on top.
# bench_outputs and other_outputs are `tutto` and `altre` of g1-g2/banco/tb_pico_porte.sv, byte by byte.
FINGERPRINTS = {
    'bench_outputs': [('trap', 'mem_valid', 'mem_instr'), 'mem_wstrb', 'mem_addr', 'mem_wdata'],
    'other_outputs': [('pcpi_valid', 'trace_valid'), 'pcpi_rs1', 'pcpi_rs2', 'trace_data', 'pcpi_insn', 'eoi'],
    'mem_la_read': ['mem_la_read'], 'mem_la_write': ['mem_la_write'], 'mem_la_addr': ['mem_la_addr'],
    'mem_la_wdata': ['mem_la_wdata'], 'mem_la_wstrb': ['mem_la_wstrb']}
WIDTH = {'trap': 1, 'mem_valid': 1, 'mem_instr': 1, 'mem_wstrb': 4, 'mem_addr': 32, 'mem_wdata': 32, 'pcpi_valid': 1,
         'trace_valid': 1, 'pcpi_rs1': 32, 'pcpi_rs2': 32, 'trace_data': 36, 'pcpi_insn': 32, 'eoi': 32, 'mem_la_read': 1,
         'mem_la_write': 1, 'mem_la_addr': 32, 'mem_la_wdata': 32, 'mem_la_wstrb': 4}


def item_bytes(item):
    return 1 if isinstance(item, tuple) else (WIDTH[item] + 7) // 8


def always_zero(name, cycles):
    """Fingerprint of a group of outputs that are 0 in every cycle: each zero byte only multiplies by the prime."""
    n = cycles * sum(map(item_bytes, FINGERPRINTS[name]))
    return f'{FNV_START * pow(FNV_PRIME, n, 1 << 64) & MASK64:016x}'


class Fingerprints:
    def __init__(self):
        self.h = dict.fromkeys(FINGERPRINTS, FNV_START)

    def add(self, v):
        """One cycle: `v` has the value of each of the 18 outputs."""
        for name, items in FINGERPRINTS.items():
            h = self.h[name]
            for item in items:
                if isinstance(item, tuple):
                    x = 0
                    for bit in item:
                        x = x << 1 | v[bit]
                    h = (h ^ x) * FNV_PRIME & MASK64
                else:
                    for x in v[item].to_bytes(item_bytes(item), 'little'):
                        h = (h ^ x) * FNV_PRIME & MASK64
            self.h[name] = h

    def values(self):
        return {name: f'{h:016x}' for name, h in self.h.items()}
