"""The numbers written in RISULTATI.md, counted again from results/. Usage: python3 -I check_text.py [RISULTATI.md]      exit 1 if one is not in the text"""
import pathlib
import re
import sys

here = pathlib.Path(__file__).resolve().parent
R = here / 'results'
page = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else here / '../../../docs/rtl-fpga/unseen-faults/RISULTATI.md').read_text(encoding='utf-8')


def table(name):
    """label -> the word that follows it: SEEN, NOT, EFFECT, NO, UNKNOWN"""
    rows = re.findall(r'^(\d+-\d+) (\w+)', (R / name).read_text(encoding='utf-8'), re.M)
    return dict(rows)


def seen(name):
    return {k for k, v in table(name).items() if v == 'SEEN'}


def percent(a, b):
    return f'{100 * a / b:.1f} %'.replace('.', ',')


states, old_states = seen('exam-states.txt'), seen('training-and-old-states.txt')
one, two = table('exam-effect-1.txt'), table('exam-effect-2.txt')
none = {k for k in two if one[k] == two[k] == 'NO'}
count = len(two) - len(none)
before = seen('exam-old-tests.txt')
programs = set(re.findall(r'^(\d+-\d+) SEEN by .*(?:short|mt-mm_2)', (R / 'exam-old-tests.txt').read_text(encoding='utf-8'), re.M))
more = {k for k in re.findall(r'^(\d+-\d+) series \d SEEN', (R / 'exam-old-tests-more.txt').read_text(encoding='utf-8'), re.M)}
first, second = table('old-effect-1.txt'), table('old-effect-2.txt')
old_count = sum(v != 'NO' for v in second.values())
training = table('training-effect-2.txt')
training_count = sum(v != 'NO' for v in training.values())
unknown = [sum(v == 'UNKNOWN' for v in t.values()) for t in (one, first)]
lr10 = [(R / f'lr10-seed-{s}.txt').read_text(encoding='utf-8') for s in (1, 2)]
pieces = [sum(int(n) for n in re.findall(r'^EQUAL: (\d+) states from \d+, style paths:1000, seed [12], .* 0 differences', t, re.M)) for t in lr10]
uniform = {k: (int(n), int(of)) for k, n, of in re.findall(r'^(\d+-\d+) SEEN by (\d+) of (\d+) states', (R / 'unseen-uniform-states.txt').read_text(encoding='utf-8'), re.M)}
other = {k: int(n) for k, n in re.findall(r'^(\d+-\d+) .* another value in (\d+)', (R / 'unseen-uniform-states.txt').read_text(encoding='utf-8'), re.M)}
often = sum(n >= 200 for n in other.values())
rows = re.findall(r'^\| ([A-Z, ]+) \| ([a-z ]+) \|', (here / '../../../docs/rtl-fpga/unseen-faults/gstack/08-rilettura-risultati.md').read_text(encoding='utf-8'), re.M)
external = sorted(g.split(', ')[0] for g, who in rows if who in ('esterno', 'tutti e due'))
gstack = sorted(g.split(', ')[-1] for g, who in rows if who in ('gstack', 'tutti e due'))

wanted = {
    'exam, seen': f'{percent(len(states), count)} dei guasti che contano ({len(states)} su {count})',
    'exam, tests of before': f'{percent(len(before | more), count)} ({len(before | more)})',
    'exam, three series and two programs': f'{len(before)} ({percent(len(before), count)})',
    'exam, with the two programs': f'{len(states | programs)} su {count} ({percent(len(states | programs), count)})',
    'exam, without effect': f'| Non cambiano niente (due risolutori) | {len(none)} |',
    'old, seen': f'{len([k for k in second if k in old_states])} su {old_count}',
    'training, seen': f'{len([k for k in training if k in old_states])} su {training_count}',
    'no answer of the first solver': f'Per altri {sum(unknown)} il primo risolutore non ha finito: {unknown[0]} dell\'esame',
    'shown in the engine': f'{len(table("exam-shown.txt"))} su {len(table("exam-shown.txt"))} nell\'esame, {len(table("old-shown.txt"))} su {len(table("old-shown.txt"))} nei vecchi',
    'lr10, states': f'{sum(pieces) // 1000}.000 stati a caso, 0 differenze',
    'reached': f'Sì, per tutti e {len(seen("reach.txt"))}',
    'why they escaped': f'in {often} l\'istruzione',
}
wrong = [f'{k}: "{v}"' for k, v in wanted.items() if v not in page]
if uniform != {'1-8': (1, 2000), '3-36': (1, 2000)}:
    wrong.append(f'seen once each in 2,000 states at random: {uniform}')
if [k for k, n in other.items() if n == 0] != ['3-18', '3-24'] or not 0 < other['3-36'] < 20 or often != 15:
    wrong.append(f'15 often, 1 rarely, 2 never: {other}')
if gstack != ['BASSO'] * 3 + ['MEDIO'] or external != ['BASSO'] * 3 + ['MEDIO']:
    wrong.append(f'grades of round 5: gstack {gstack}, external {external}')
if wrong:
    sys.exit('not as in the results:\n' + '\n'.join(wrong))
print(f'the {len(wanted)} lines of numbers of RISULTATI.md, the 2 seen once and the grades of round 5 are as in the results')
