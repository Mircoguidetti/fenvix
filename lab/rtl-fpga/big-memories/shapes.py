"""What it costs to divide a memory of DEPTH entries of WIDTH bits, in the two shapes of the plan (docs/rtl-fpga/big-memories/PIANO.md, section 2).

    python3 -I shapes.py            the table of the plan

Counted, for one read port: cores that hold a piece; words read (LLD); MUX to choose among the banks; messages (one address word to each core, one data
word back for each LLD). The largest piece is one core: 32,768 words of 16 bits. Counted twice: with the formula, and by building the pieces one at a time."""
CORE = 32768


def ceil(a, b):
    return -(-a // b)


def formula(width, depth, lanes):
    """lanes: every word of 16 bits of the entry in a memory of its own; if not, whole entries"""
    words = ceil(width, 16)
    each = 1 if lanes else words
    bank = CORE if lanes else 1 << (CORE // words).bit_length() - 1     # a power of 2, so that the bank is a field of the address
    banks = ceil(depth, bank)
    pieces = banks * (words if lanes else 1)
    reads = pieces * each
    return dict(pieces=pieces, reads=reads, mux=words * (banks - 1), messages=pieces + reads)


def built(width, depth, lanes):
    words = ceil(width, 16)
    bank = 1
    while 2 * bank * (1 if lanes else words) <= CORE:
        bank *= 2
    pieces, first = [], 0
    while first < depth:
        for group in ([[i] for i in range(words)] if lanes else [list(range(words))]):
            pieces.append((first, min(bank, depth - first), group))
        first += bank
    seen = sum(n * len(g) for _f, n, g in pieces)
    assert seen == depth * words and all(n * len(g) <= CORE for _f, n, g in pieces)
    reads = sum(len(g) for *_x, g in pieces)
    mux = sum(len({f for f, _n, g in pieces if i in g}) - 1 for i in range(words))
    return dict(pieces=len(pieces), reads=reads, mux=mux, messages=len(pieces) + reads)


def main():
    print(f'{"memory":>16} {"shape":>14} {"pieces":>7} {"LLD":>5} {"MUX":>5} {"messages":>9}')
    for name, width, depth in (('131072 x 76', 76, 131072), ('32768 x 32', 32, 32768), ('40000 x 16', 16, 40000), ('16384 x 39', 39, 16384), ('262144 x 32', 32, 262144)):
        for lanes in (False, True):
            a, b = formula(width, depth, lanes), built(width, depth, lanes)
            assert a == b, (name, a, b)
            print(f'{name:>16} {"16-bit slices" if lanes else "whole entries":>14} {a["pieces"]:7} {a["reads"]:5} {a["mux"]:5} {a["messages"]:9}')


if __name__ == '__main__':
    main()
