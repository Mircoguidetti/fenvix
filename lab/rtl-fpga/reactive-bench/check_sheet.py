"""Recomputes from the data the main numbers written in RISULTATI.md and stops at the first sentence or row that is not there.

usage: python check_sheet.py   -> "N pieces of the sheet agree with the data", or the pieces that do not
"""
import collections
import csv
import pathlib
import sys
from decimal import ROUND_HALF_UP, Decimal

HERE = pathlib.Path(__file__).parent
SHEET = HERE / '../../../docs/rtl-fpga/reactive-bench/RISULTATI.md'
VERILATOR = 1000 / 19.96
ENOUGH = 'sì', 'sì, con memoria'
dot = '{:,.0f}'.format


def rows(name):
    with open(HERE / name, newline='') as f:
        return list(csv.DictReader(f, delimiter=';'))


def it(x, digits=1):
    return str(Decimal(repr(x)).quantize(Decimal(1).scaleb(-digits), ROUND_HALF_UP)).replace('.', ',')


def times(cycles, clock, bench=0.0):
    return (VERILATOR + bench) / (cycles / clock + bench)


def span(cycles, clock, low=2.29, high=1.29):       # speeds with the two times of the packets
    a, b = it(times(cycles, clock, low)), it(times(cycles, clock, high))
    return a if a == b else f'{a}-{b}'


def pieces():
    drivers, discarded = rows('drivers.csv'), rows('discarded.csv')
    group = {'UVM': [r for r in drivers if r['kind'] == 'uvm'], 'cocotb': [r for r in drivers if r['kind'] == 'cocotb'], 'Insieme': drivers}
    dep = {k: [r for r in g if r['A'] != '0'] for k, g in group.items()}
    share = {k: it(100 * len(dep[k]) / len(g), 0) for k, g in group.items()}
    every = dep['Insieme']
    n, total = len(every), len(drivers)
    answers = {c: [sum(r['C'] == c for r in dep[k]) for k in group] for c in ('sì', 'sì, con memoria', 'fermata', 'no')}
    enough = sum(r['C'] in ENOUGH for r in every)
    back = sum(r['reads_back'] == 'yes' for r in every)
    same = sum(r['B'] == 'stesso' for r in every)
    yield f'{n} su {total} ({share["Insieme"]}%). UVM {len(dep["UVM"])} su {len(group["UVM"])}, cocotb {len(dep["cocotb"])} su {len(group["cocotb"])}.'
    yield f'dal {it(100 * (enough - back) / n, 0)}% al {it(100 * enough / n, 0)}% di quei {n}'
    yield f'per {enough} su {n} ({it(100 * enough / n, 0)}%)'
    yield f'Per {back} di questi il test'
    yield f'il conto scende a {enough - back} ({it(100 * (enough - back) / n, 0)}%)'
    yield f'{total} piloti in {len({r["repo"] for r in drivers})} repository pubblici'
    classes = dot(total + len(discarded)).replace(',', '.')
    yield f'({classes} classi: {total} piloti, ' + dot(len(discarded)).replace(',', '.') + ' scartate)'
    assert {r['repo'] for r in every} == {r['repo'] for r in drivers}
    yield f'hanno {sum(c for _, c in collections.Counter(r["repo"] for r in drivers).most_common(3))} piloti su {total}'
    for k, g in group.items():
        yield f'| {k} | {len(g)} | **{len(dep[k])} ({share[k]}%)** | {sum(r["A"] == "1" for r in dep[k])} | {sum(r["A"] == "2" for r in dep[k])} |'
    yield f'**{same} dei {n} rispondono'
    for a, b, both in answers.values():
        yield f'| {a} | {b} | **{both}** |'
    yield f'I {back} da guardare con il cliente** sono dentro i {answers["sì"][2]}'
    yield f'Almeno altri {sum(r["reads_back"] == "yes" for r in drivers) - back} piloti non guardano'
    stop = [r for r in every if r['C'] == 'fermata']
    late = sum(r['B'] == 'stesso' for r in stop)
    yield f'Vale per {len(stop) - late} dei {len(stop)}: gli altri {late} '

    data = {(r['table'], r['exchange'], r['case'], r['clock_mhz']): float(r['value']) for r in rows('speed.csv')}
    low, middle, high = (data['A cycles_reactive', '1919', k, '250.0'] for k in ('lowest', 'median', 'highest'))
    yield f'({dot(middle)} cicli; da {dot(low)} a {dot(high)}) | non contato | **{it(times(middle, 250))}×** (da {it(times(high, 250))} a {it(times(low, 250))}) | {it(times(middle, 229.9))}× |'.replace(',', '.', 3)
    for bench, name, bold in (17.1, 'UVM corretto, 17,1 µs', '**'), (36, 'cocotb, circa 36 µs', ''), (56.9, 'UVM di oggi, 56,9 µs', ''):
        yield f'| {name} | {bold}{it(times(middle, 250, bench))}×{bold} | {it(times(middle, 229.9, bench))}× |'
    for lane, text in ('lane', '18 programmi con corsia'), ('none', '12 programmi senza corsia'):
        v = data['F answer in the FPGA', '-', f'median, {lane} 0 us, clock / 1', '250.0']
        yield f'{text} ({v:,.0f} cicli) | pacchetti, 1,29-2,29 µs | **'.replace(f'{v:,.0f}', f'{v:,.0f}'.replace(',', '.')) + f'{span(v, 250)}×** | {span(v, 229.9)}× |'
        yield f'| lo stesso, motore più lento del 15% | {span(v, 250 / 1.15)}× | {span(v, 229.9 / 1.15)}× |'
    yield f'sono {span(2064, 250)}× e {span(2228, 250)}×; {span(2064, 250 / 1.15)}× e {span(2228, 250 / 1.15)}× con il 15%'
    yield 'si ferma a ' + '; con '.join(f'{x}{it((VERILATOR + b) / b)}×' for x, b in (('', 17.1), ('36 µs a ', 36), ('56,9 µs a ', 56.9)))
    fast = data['A cycles', '1919', 'median', '250.0']
    line = []
    for every_n in 1, 2, 5, 10, 20, 100:
        mean = fast + (middle - fast) / every_n
        cell = '-'.join(dict.fromkeys(it(times(mean, 250, 17.1 / every_n + p)) for p in (2.29, 1.29)))
        line.append(f'**{cell}**' if every_n == 10 else cell)
    yield '| Volte Verilator | ' + ' | '.join(line) + ' |'
    for exchange, name in (1919, '1.919 cicli, quello previsto'), (1636, '1.636 cicli, la stima più bassa'):
        lr10 = middle - 2 * (1919 - exchange)
        yield (f'| {name} | {it(times(2 * exchange, 250))}× | {it(times(2 * exchange - 288, 250))}-{it(times(2 * exchange - 533, 250))}× '
               f'| {it(times(lr10 - 288, 250))}-{it(times(lr10 - 533, 250))}× |')
    computer = f'{it(times(middle, 250, 56.9))}-{it(times(middle, 250, 17.1))}'
    lanes = [data['F answer in the FPGA', '-', f'median, {lane} 0 us, clock / 1', '250.0'] for lane in ('none', 'lane')]
    best, slower = (f'{it(times(lanes[0], c, 2.29))}-{it(times(lanes[1], c, 1.29))}' for c in (250, 250 / 1.15))
    yield f'porta da {computer} volte Verilator a {best}.** Le {computer} volte sono'
    yield f'({it(times(middle, 250))} senza contarlo). Le {best} diventano {slower} se'
    bell = f'da {it(times(middle, 250))} a {it(times(middle - 288, 250))}-{it(times(middle - 533, 250))}'
    yield f'Leggere senza campanello porta {bell}. Con la stima più bassa dello scambio si arriva a {it(times(middle - 566 - 533, 250))}. E con un banco UVM da 17,1 µs per ciclo il tetto è {it((VERILATOR + 17.1) / 17.1)} volte'
    yield f'di quei {enough} piloti'
    yield f'il {it(times(middle, 250))}× diventa {it(times(data["A cycles_reactive", "2700", "median", "250.0"], 250))}×'
    yield f'da {it(times(middle, 250, 17.1))}× a {slower.split("-")[0]}-{best.split("-")[1]}×'
    yield f'Da {bell[3:].replace(" a ", "× a ")}× senza contare il banco; contandolo resta a {it(times(middle - 288, 250, 17.1))}-{it(times(middle - 533, 250, 17.1))}×'
    yield (f'si tolgono 500 cicli, da {it(times(middle, 250))}× a {it(times(middle - 500, 250))}×; con il campanello tolto, '
           f'{it(times(middle - 788, 250))}-{it(times(middle - 1033, 250))}×')
    yield f'perdere altri {round((middle - 1099 - VERILATOR / 4 * 250) / 10) * 10} cicli circa'
    yield f'al clock più alto visto, è {it(times(middle, 229.9, 56.9))}-{it(times(middle, 229.9, 17.1))}×'
    for aim in 4, 5.5:
        yield f'per {it(aim, 1) if aim % 1 else aim}×' + (' servono al massimo ' if aim == 4 else ' ') + dot(int(VERILATOR / aim * 250)).replace(',', '.')


if __name__ == '__main__':
    text = SHEET.read_text().replace('Per 4×', 'per 4×')
    wanted = list(pieces())
    missing = [p for p in wanted if p not in text]
    for p in missing:
        print('NOT IN THE SHEET:', p)
    print(f'{len(wanted) - len(missing)} pieces of the sheet agree with the data, {len(missing)} do not')
    sys.exit(bool(missing))
