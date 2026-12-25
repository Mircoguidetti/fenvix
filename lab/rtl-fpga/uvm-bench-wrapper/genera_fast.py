"""g1-g2/genera.py, not changed, with a faster way to read the state of the chip in the random comparison.
Usage: python -I genera_fast.py G12_DIR [arguments of genera.py]

At every cycle the comparison reads from Verilator, as text, every signal and memory word of the chip: 16 MB and 136,000 lines on
the 6-core chip, and reading them all again takes 1.1 s for each of the two models (MEASURED). Here only the lines that changed since the
cycle before are read again; what the comparison gets is the same. At every 50th cycle the original function reads all the
lines too, and a difference stops everything."""
import re
import sys

sys.path.insert(0, sys.argv[1])
import genera  # noqa: E402

CC = genera.CC
Original = CC.ModelloVerilator
LINE = re.compile(r'R (.+) ([0-9a-fA-F]+)|M (.+) (-?\d+) (-?\d+)((?: -?\d+:[0-9a-fA-F]+)*)')


class Fast(Original):
    CHECK = 50
    calls = 0

    def stato_grezzo(self):
        lines = self.lib.vl_stato().decode().split('\n')
        full = self.calls % self.CHECK == 0
        if self.calls and len(lines) == len(self.before):
            regs, mems, digits = dict(self.regs), dict(self.mems), dict(self.digits)
            for new in [a for a, b in zip(lines, self.before) if a != b]:
                m = LINE.fullmatch(new)
                if not m:
                    raise CC.V.ErroreVerilator(f'state of the chip in Verilator: line not understood: {new[:200]}')
                name = re.sub(r'\\(\S+) ', r'\1', m.group(1) or m.group(3))
                if m.group(1):
                    regs[name] = int(m.group(2), 16)
                    digits[name] = {len(m.group(2))}
                else:
                    words = [y.split(':') for y in m.group(6).split()]
                    mems[name] = (int(m.group(4)), int(m.group(5)), {int(k): int(v, 16) for k, v in words})
                    digits[name] = {len(v) for _k, v in words}
        elif self.calls:
            raise CC.V.ErroreVerilator('the number of signals of the chip changed during the run')
        if full:
            whole = super().stato_grezzo()
            if self.calls and ((regs, mems) != whole or digits != self.cifre):
                raise CC.V.ErroreVerilator('the faster reading of the state is not the same as the original one')
            (regs, mems), digits = whole, self.cifre
        self.calls += 1
        self.before, self.regs, self.mems, self.digits, self.cifre = lines, regs, mems, digits, digits
        return regs, mems


CC.ModelloVerilator = Fast
if __name__ == '__main__':
    sys.argv[:2] = [sys.argv[0]]
    genera.main()
