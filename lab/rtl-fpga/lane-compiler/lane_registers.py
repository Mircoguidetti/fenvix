"""Registers of the lane: 16 banks of 256. The schedule has already chosen the bank of every value; here each value gets its place inside.

In a bank, a linear scan over the real issue cycles: a register is free again when its last reader issues, because whoever writes it
from that cycle on is seen only later. Masters, copies, constants and chip outputs keep their register for the whole Vcycle.
"""
import collections
import heapq

from schedule import DEPTH, fixed_values, read_fields


class LaneFull(Exception):
    """a bank needs more registers than it has"""


def allocate(graph, result, depth=DEPTH):
    """-> {value: register of the lane}; `depth` is the limit, the banks are always 256 registers apart"""
    lane, last_read, output_at = graph.lane, {}, graph.plan.posto_uscita
    for z in graph.nodes:
        if z.core == lane:
            for x in read_fields(z):
                last_read[x] = max(last_read.get(x, -1), z.t)
    held = collections.defaultdict(list)
    for x, _group in fixed_values(graph):
        held[result.bank[x]].append(x)
    lives = collections.defaultdict(list)                   # bank -> [(born, value, free from; None = never)]
    for z in graph.nodes:
        if z.core == lane and z.tipo == 'op':
            x = z.scrive
        elif z.tipo == 'invio' and z.dest == lane:
            x = z.x
        else:
            continue
        lives[result.bank[x]].append((z.t, x, None if output_at.get(x) == lane else max(z.t, last_read.get(x, z.t))))
    out = {}
    for bank in sorted(held.keys() | lives.keys()):
        place = {x: i for i, x in enumerate(held[bank])}
        used, free, busy = len(place), [], []               # free places; (free from, place)
        for born, x, end in sorted(lives[bank], key=lambda v: v[:2]):
            while busy and busy[0][0] <= born:
                heapq.heappush(free, heapq.heappop(busy)[1])
            if free:
                place[x] = heapq.heappop(free)
            else:
                place[x], used = used, used + 1
            if end is not None:
                heapq.heappush(busy, (end, place[x]))
        if used > depth:
            raise LaneFull(f'lane bank {bank}: {used} registers, more than {depth}')
        out.update((x, bank * DEPTH + i) for x, i in place.items())
    return out
