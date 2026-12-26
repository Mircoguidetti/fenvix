"""The files of host/words.h: what the cores of the real FPGA load before a recorded run, and what they hold after it."""
import hashlib
import os
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import shape  # noqa: E402

MAGIC, VERSION, SPACE = 0x57584E46, 1, 1 << 18
SHAPE_ORDER = ('nx', 'ny', 'l', 'dt', 'cn', 'w', 'cp', 'nlot', 'nag', 'xf', 'nrighe', 'nrac', 'ncon', 'p')
HEADER = struct.Struct('<2I14I9I32s')
READS_BACK, ZEROS = 1 << 31, 1 << 30
MACHINE = 1 << 31


def reads_back(address):
    """can the host read there what it has written? The tables of the machine (zones 1-5) are write only (fnx4_macchina.sv)"""
    return address < MACHINE or address >> 28 & 7 == 0


def pieces(words):
    """[(address, value)] in order -> [(address, [value, ...])]: addresses one after the other, in one space, all zeros or not"""
    out = []
    for a, v in words:
        last = out[-1] if out else None
        if last and a == last[0] + len(last[1]) and a % SPACE:
            last[1].append(v)
        else:
            out.append((a, [v]))
    return [q for a, v in out for q in _by_zeros(a, v)]


def _by_zeros(a, v, least=16):
    """a long row of zeros becomes a piece of its own"""
    start, i, n = 0, 0, len(v)
    while i < n:
        j = i
        while j < n and not v[j]:
            j += 1
        if j - i >= least:
            if i > start:
                yield a + start, v[start:i]
            yield a + i, v[i:j]
            start = j
        i = max(j, i + 1)
    if start < n:
        yield a + start, v[start:]


def body(qs):
    out = []
    for a, v in qs:
        zeros = not any(v)
        out.append(struct.pack('<2I', a, len(v) | (READS_BACK if reads_back(a) else 0) | (ZEROS if zeros else 0)))
        if not zeros:
            out.append(struct.pack(f'<{len(v)}Q', *v))
    return b''.join(out)


def write(path, rec, real, run_address, words):
    """`rec`: a Recorded. words: of memory that its program uses in each core"""
    c, lim = rec.conf, rec.car.lim
    need = dict(nx=c['NX'], ny=c['NY'], l=c['L'], dt=lim['DT'], cn=lim['CN'], w=words, cp=lim['CP'], nlot=lim['NLOT'], nag=lim['NAG'], xf=lim['XF'], nrighe=lim['NRIGHE'], nrac=lim['NRAC'], ncon=lim['NCON'],
                p=max(map(len, rec.car.istr.values()), default=0))
    load, (sa, sv) = pieces(rec.car.scritture(real, 0)), rec.state(real)
    state = pieces(list(zip(sa, sv)))
    data = HEADER.pack(MAGIC, VERSION, *(need[k] for k in SHAPE_ORDER), rec.n, real, rec.asked, rec.mask, rec.done, run_address, len(rec.car.partenze[real]), len(load), len(state),
                       hashlib.sha256(open(rec.path, 'rb').read()).digest()) + body(load) + body(state)
    with open(path, 'wb') as f:
        f.write(data + hashlib.sha256(data).digest())


def header(data):
    """{name: value} of the header"""
    v = HEADER.unpack_from(data)
    return dict(zip(('magic', 'version', *SHAPE_ORDER, 'fpgas', 'real', 'vcycles', 'mask', 'until', 'run_address', 'departures', 'loads', 'states', 'recording'), v))


def sealed(data):
    """the same bytes with a right digest: only for the tests that must get past it"""
    return data[:-32] + hashlib.sha256(data[:-32]).digest()
