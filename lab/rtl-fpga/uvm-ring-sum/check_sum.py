"""The sum of rtl/pk_ring_sum.sv by itself: what it sees always. Usage: python3 -I check_sum.py      Exit 0 only if everything holds.
A CRC is linear: a fault passes only if the sum of the wrong bits alone, from 0, is 0; so each guarantee is a statement on those bits, whatever the data are.
Written again here from the polynomial, not from ring_sum.h: sum_test.cpp compares ring_sum.h with the logic, and sum_test makes the lines VECTOR and VECTORBUS again and ties the two together."""
import math
import random

P = 1 << 64 | 0x1b
ok = True


def say(good, what):
    global ok
    ok &= bool(good)
    print('OK ' if good else 'BAD', what)


def rem(a):                                             # a polynomial of any length, divided by P
    while a.bit_length() > 64:
        a ^= P << a.bit_length() - 65
    return a


def times(a, b):
    r = 0
    while b:
        r ^= a if b & 1 else 0
        a, b = a << 1, b >> 1
    return rem(r)


def power(e):                                           # x^e
    r, a = 1, 2
    while e:
        r = times(r, a) if e & 1 else r
        a, e = times(a, a), e >> 1
    return r


ORDER, FACTORS = 2**64 - 1, (3, 5, 17, 257, 641, 65537, 6700417)
say(math.prod(FACTORS) == ORDER and all(all(p % d for d in range(2, int(p**.5) + 1)) for p in FACTORS), 'the factors of 2^64-1 are prime and complete')
say(power(ORDER) == 1 and all(power(ORDER // p) != 1 for p in FACTORS), 'the polynomial is primitive: x^n = 1 only if n is a multiple of 2^64-1')
say(math.gcd(64, ORDER) == 1, 'so two words of 64 bits that change places are seen at any distance, and two wrong bits too, up to 2^64-2 bits apart')

# Wrong bits that all lie in 64 bits in a row are a polynomial below x^64 times x^n: never a multiple of P. This holds only if the bits go in as they lie in the
# memory. Here: the place of each bit of a head or of {mask, data} in the stream must fall by one when the bit rises by one.
for name, parts in (('head of a core, 83 bits', (19, 64)), ('head of a request, 88 bits', (24, 64)), ('{mask, data}, 72 bits', (8, 64)), ('event, 38 bits', (38,))):
    width, place, left = sum(parts), {}, sum(parts)
    slots = {19: 32, 24: 32, 8: 8, 64: 64, 38: 64}      # the room that the sum gives to each part
    at = 0
    for i in range(len(parts) - 1, -1, -1):             # from the last part back
        low = sum(parts[i + 1:])
        for b in range(parts[i]):
            place[low + b] = at + b
        at += slots[parts[i]]
    say(all(place[b] == b for b in range(width)), f'{name}: near in the memory, near in the sum')
say(power(1024) == sum(1 << i for i in (48, 16, 4, 3, 1)), 'x^1024 = x^48 + x^16 + x^4 + x^3 + x')
blind = []
for m in range(1, 1 << 12):                             # multiples of P: the patterns of wrong bits that pass
    r = 0
    for i in range(12):
        r ^= P << i if m >> i & 1 else 0
    blind.append((r.bit_count(), r.bit_length()))
short = min(blind)
say(short == (5, 65), f'the shortest pattern that is never seen, among the first 4,095: {short[0]} bits, spread over {short[1]}')
say(sum(b[1] <= 65 for b in blind) == 1, 'and it is the only one that fits in 65 bits in a row')


def after(s, x, room):                                  # x goes in behind s, in as many bits
    return rem(s << room) ^ x


def request(head, banks):                               # request() of ring_sum.h: banks {mask, data}, from the one of the address on
    s, first, have = 0, head >> 3 & 7, head >> 45 & 255
    if not ((head >> 42 & 7) < 2 and head >> 36 & 7 == 7):
        for i in range(8):
            if have >> (first + i & 7) & 1:
                word = banks[first + i & 7]
                s = after(after(s, word >> 64, 8), word & 2**64 - 1, 64)
    return after(after(s, head >> 64, 32), head & 2**64 - 1, 64)


def bus_record(s, head, banks, event):                   # bus_record() of ring_sum.h
    return after(after(times(s, power(1024)), request(head, banks), 64), event, 64)


def record(s, head, words, mask, over=0):               # tile_record of ring_sum.h, as one long division
    head |= over << 82
    for j in range(8):
        if mask >> j & 1 and not over:
            s = rem(s << 64) ^ words[j]
    s = rem(s << 32) ^ head >> 64
    return rem(s << 64) ^ head & 2**64 - 1


dice = random.Random(1)
start = 0x666e7872696e << 16 | 9 << 8 | 1
mask = 0b10110111
words = [dice.getrandbits(64) for _ in range(8)]
head = (dice.getrandbits(82) & ~(255 << 41)) | mask << 41
good = record(start, head, words, mask)
seen = tried = 0
for i in range(83 - 1):                                 # one and two wrong bits of the head, mask, address and size included: the number of words stays the same here
    for j in range(i, 82):
        seen += record(start, head ^ (1 << i | 1 << j if i != j else 1 << i), words, mask) != good
        tried += 1
bits = [(j, b) for j in range(8) if mask >> j & 1 for b in range(64)]
for x, (j, b) in enumerate(bits):
    for k, c in dice.sample(bits, 60):
        w = list(words)
        w[j] ^= 1 << b
        if (k, c) != (j, b):
            w[k] ^= 1 << c
        seen += record(start, head, w, mask) != good
        tried += 1
say(seen == tried, f'one and two wrong bits, tried on a record: {seen} of {tried} seen')
say(record(start ^ 1, head, words, mask) != good and all(times(power(64 * n), 1 ^ 2) for n in range(1, 2000)),
    'another name at the start, same records: another sum, however many records')
# the group of 5 wrong bits within 13 that passed when data went in before the mask (review of the plan)
banks = [dice.getrandbits(72) for _ in range(8)]
ask = (dice.getrandbits(88) & ~(7 << 42 | 7 << 36 | 255 << 45)) | 6 << 36 | 0b11111111 << 45
event = dice.getrandbits(38)
near = sum(1 << b for b in (56, 64, 65, 67, 68))
say(request(ask, [w ^ (near if i == 2 else 0) for i, w in enumerate(banks)]) != request(ask, banks), 'five wrong bits across data and mask')
bus = bus_record(start, ask, banks, event)
# One and two wrong bits, anywhere in four whole records in a row: every single wrong bit changes the sum in its own way, never 0 and never as another one does,
# so no two of them cancel each other. On a bus this was false when the ring moved on by 128 bits for each request (review 2).
RECORDS = 4


def ring(kind, wrong=None):                             # wrong: record, part, bit. The bits that say how many words there are stay as they are
    s = start
    for r in range(RECORDS):
        part = lambda p, x: x ^ (1 << wrong[2] if wrong and wrong[:2] == (r, p) else 0)
        if kind == 'core':
            s = record(s, part(8, full), [part(i, w) for i, w in enumerate(words)], 255)
        else:
            s = bus_record(s, part(8, ask & ~(7 << 3)), [part(i, w) for i, w in enumerate(banks)], part(9, event))
    return s


full = head | 255 << 41
for kind, parts in (('core', [64] * 8 + [82]), ('bus', [72] * 8 + [88, 38])):
    keep = range(41, 49) if kind == 'core' else (3, 4, 5, 36, 37, 38, 42, 43, 44, *range(45, 53))
    places = [(r, p, b) for r in range(RECORDS) for p, width in enumerate(parts) for b in range(width) if p != 8 or b not in keep]
    clean, ways = ring(kind), set()
    for w in places:
        ways.add(ring(kind, w) ^ clean)
    say(0 not in ways and len(ways) == len(places), f'{RECORDS} whole records of a {kind} in a row: {len(places)} wrong bits, {len(ways)} different sums, so any two are seen')
print('VECTORBUS', *(f'{x:x}' for x in (start, event, ask & 2**64 - 1, ask >> 64, *(y for w in banks for y in (w & 2**64 - 1, w >> 64)), bus)))
print('VECTOR', *(f'{x:x}' for x in (start, head & 2**64 - 1, head >> 64, *words, good)))
raise SystemExit(not ok)
