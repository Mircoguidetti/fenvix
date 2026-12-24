"""The rule that picks the number of Verilator (docs/rtl-fpga/verilator-lr10/PIANO.md, section 3). Written again in choose.awk.

Usage: python3 -I choose.py QUESTION results.txt
  top4           the four fastest of the wide scan (one run each)
  winner-select  highest median of the "select" runs; if none has three runs, the fastest of the scan
  winner-clang   the faster of the previous one and "thread-pgo" (what "full-pgo" starts from)
  winner-all     highest median among the previous ones and all the other configurations
  report         the lines for the person: number, best without profiles, paper, what is missing, what disturbed the runs, reference for 5.5x
Answers are lines "configuration threads placement kHz". A build with one wrong run (configuration + threads) is out for good; one that ran
out of time is out only in that placement.
results.txt: PLAN|guide|threads|placement   (what the scan must measure)
             RUN|stage|configuration|threads|placement|kHz|seconds|ok, wrong or late|notes
"""
import statistics
import sys

ARTICLE = 9.27          # kHz, Parendi (arXiv 2403.04714 v2) table 3, lr10, best multithreaded Verilator: reported
STEADY = 0.9            # two runs of the same thing further apart than this: something disturbed the machine
OTHERS = ('paper', 'guide-gcc', 'thread-pgo', 'full-pgo')
PROFILES = ('thread-pgo', 'full-pgo')

rows = [x.rstrip('\n').split('|') for x in open(sys.argv[2])]
runs = [r for r in rows if r[0] == 'RUN']
plan = [tuple(r[1:4]) for r in rows if r[0] == 'PLAN']
wrong = {(r[2], r[3]) for r in runs if r[7] == 'wrong'}
late = {tuple(r[2:5]) for r in runs if r[7] == 'late'}


def groups(stage, least, late_too=False):
    """[(kHz median, all kHz, (configuration, threads, placement))] in order of appearance, without what is out"""
    found = {}
    for r in runs:
        if r[1] == stage and (r[2], r[3]) not in wrong and r[7] == 'ok' and (late_too or tuple(r[2:5]) not in late):
            found.setdefault(tuple(r[2:5]), []).append(float(r[5]))
    return [(statistics.median(v), v, k) for k, v in found.items() if len(v) >= least]


def fastest(candidates):
    return sorted(candidates, key=lambda c: -c[0])       # stable: on a tie the first one measured


def winner_select():
    return fastest(groups('select', 3))[:1] or fastest(groups('scan', 1))[:1]


def show(candidates):
    return [f'{" ".join(k)} {m:.4f}' for m, _, k in candidates]


def report():
    out, final = [], fastest(groups('final', 5))[:1]
    every = winner_select() + groups('options', 3)
    if final:
        m, v, k = final[0]
        out.append(f'NUMBER|{m:.4f} kHz|{"|".join(k)}|median of {len(v)} new runs|min {min(v):.4f}|max {max(v):.4f}')
    else:
        out.append('NUMBER|none|the five final runs are not complete: this run gives no number')
    # a speed already reached counts here even if a later run of the same thing did not end in time
    ref = max([ARTICLE] + [c[0] for stage, least in (('select', 3), ('options', 3), ('final', 5)) for c in groups(stage, least, True)])
    out.append(f'REFERENCE|{ref:.4f} kHz|the highest of the medians of this run and {ARTICLE:.2f}|5.5x = {5.5 * ref:.2f} kHz')
    for name, some in (('NO_PROFILES', [c for c in every if c[2][0] not in PROFILES]), ('PAPER', [c for c in every if c[2][0] == 'paper'])):
        out += [f'{name}|{x}' for x in show(fastest(some)[:1])] or [f'{name}|none']
    speeds = {}                                              # all the good runs of the same thing, in every stage
    for x in runs:
        if (x[2], x[3]) not in wrong and x[7] == 'ok':
            speeds.setdefault('-'.join(x[2:5]), []).append(float(x[5]))
    apart = [f'{k} {min(v):.4f}-{max(v):.4f}' for k, v in speeds.items() if min(v) < STEADY * max(v)]
    out.append(f'UNSTEADY|the number may be too low|{", ".join(apart)}' if apart else 'UNSTEADY|nothing')
    missing = [n for n in OTHERS if n not in {c[2][0] for c in every}]
    missing += [] if groups('control', 1) else ['control']
    scanned = {c[2] for c in groups('scan', 1)}
    missing += ['-'.join(k) for k in plan if k not in scanned]
    selected = {c[2] for c in groups('select', 3)}
    missing += ['-'.join(c[2]) + '(select)' for c in fastest(groups('scan', 1))[:4] if c[2] not in selected]
    out.append(f'MISSING|the number is "at least"|{" ".join(missing)}' if missing else 'MISSING|nothing')
    return out


question = sys.argv[1]
if question == 'top4':
    answer = show(fastest(groups('scan', 1))[:4])
elif question == 'winner-select':
    answer = show(winner_select())
elif question == 'winner-clang':
    answer = show(fastest(winner_select() + [c for c in groups('options', 3) if c[2][0] == 'thread-pgo'])[:1])
elif question == 'winner-all':
    answer = show(fastest(winner_select() + groups('options', 3))[:1])
elif question == 'report':
    answer = report()
else:
    sys.exit(f'unknown question {question}')
print('\n'.join(answer))
