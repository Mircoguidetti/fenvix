"""Test 8: faults put on purpose in the new code (copies of g1-g2), each one must make a test of this folder fail.
Usage: python3 -I prova_faults.py NEW_FOLDER [FAULT,...]"""
import concurrent.futures as cf
import os
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402

M, C, G, D = 'multi_clock.py', 'guscio_comune.cpp', 'genera.py', 'cone.py'
# fault: (file, text, other text, forms of prova_forms.py that must fail: all of these, or `names SEED` for a chip of fuzz_multi.py)
FAULTS = {
    'reset seen only at the edge of the clock':
        (M, "*(f'    {line(v)}' for q, v in x.registers for line in shown_by.get(q, ()))]", ']', 'rise_nb,a'),
    'reset with another value':
        (M, "*(f'    {line(v)}' for q, v in x.registers", "*(f'    {line(v ^ 1)}' for q, v in x.registers", 'rise_nb,a'),
    'the logic between two edges does not see the reset':
        (M, "    for n, w, q in copies:\n        shown_by", "    for n, w, q in ():\n        shown_by", 'a'),
    'clocks swapped':
        (M, "    names = list(m.clocks)\n", "    names = list(m.clocks)[::-1]\n", 'a,g2'),
    'a wrong period':
        (C, "atol(x.c_str() + e + 1) / 2,", "atol(x.c_str() + e + 1) / 2 + 1,", 'a,g2'),
    # three checks see an edge out of its place: without one of them another one stops, so here all three are away (the same for the next ones with more
    # than one text)
    'the calendar of the edges is not checked':
        (C, ["if (x.next < c.next) return", "} else if (c.next != m.now) {", "if (m.steps == steps && c.next <= m.now)"],
         ["if (false) return", "} else if (false) {", "if (false)"], 'k'),
    'an edge at the same instant is not checked':
        (C, "} else if (c.next != m.now) {", "} else if (false) {", 'k'),
    'a clock made with <= is not seen':
        (C, ["if (m.steps == steps && c.next <= m.now)", "        if (c.next <= m.now)\n"], ["if (false)", "        if (false)\n"], 'g'),
    'a pulse of a reset is lost':
        (C, ["if ((same & 1) && m.ticks && x.moved && x.kind != 'i')", "if (!open || active || !m.ticks) return 0;"], ["if (false)", "return 0;"], 'd,pulse,pulse_low'),
    'an input changed with = before the tick is not seen':
        (C, ["if (x.changes != changes && (x.edges & m.edges) && (later || x.kind == 'R'))", "if (m.ticks != ticks && (x.edges & m.edges) && !first)",
             "if (m.ticks != ticks && m.inputs[i].kind == 'R')", "if (g.number != number && m.inputs[i].kind == 'R')"],
         ["if (false)"] * 4, 'rise_eq,input_eq,h'),
    'the second edge of an instant loses the <= of the first':
        (M, "*(f'      {x}' for x in [*shown, *given])]\n    else:", "]\n    else:", 'e'),
    'only one edge of a clock is used':
        (M, "(['fnx_active;'] if domain in m.used else [])", "(['fnx_active;'] if domain in m.used and edge == 'posedge' else [])", 'eval both'),
    'a reset at 1 from the start is taken for one that has just come':
        (M, "    if not need:\n        return f\n", "    return f\n", 'l,declared_1'),
    'an early fall of a reset does not reach the engine':
        (M, "if (fnx_a_{k} && fnxg_{top}_reset(", "if (0 && fnxg_{top}_reset(", 'n1,falls_early'),
    'a reset given and taken away before the first edge is not seen':
        (M, "f\"fnx_a_{k} && {x.port} !== ", "f\"0 && {x.port} !== ", 'pulse_early,pulse_early_low'),
    'a change with the edge is not seen when time does not go on':
        (M, "$realtime > 0 || fnx_edges > 0", "$realtime > 0", 'eval stuck'),
    'an input is thought to be read by no register':
        (M, "sum(1 << bit[d] for d in readers.get(n, ()))", "0", 'h'),
    'an output written by the bench is not seen':
        (M, "fnx_edges_done <= fnx_edges;', *(f'      {x}' for x in checks),", "fnx_edges_done <= fnx_edges;',", 'force'),
    'a reset given and taken away in the same instant is not seen':
        (M, "f\"{x.port} !== 1'b{0 if x.low else 1}\"", "'0'", 'no_length,no_length_high'),
    'a pulse of a reset is lost when time stands still':
        (C, ["if ((same & 1) && m.ticks && x.moved && x.kind != 'i')", "if (!open || active || !m.ticks) return 0;"],
         ["if ((same & 1) && m.ticks && x.moved && x.kind != 'i' && !first)", "return 0;"], 'orders sel'),
    'a pulse of a reset with #0 in a block that waits for it is not seen':
        (C, "if (!open || active || !m.ticks) return 0;", "return 0;", 'orders mix'),
    'a reset that rises with a clock at time 0 is not seen':
        (C, ["if (m.ticks != ticks && m.inputs[i].kind == 'R')", "if (g.number != number && m.inputs[i].kind == 'R')"], ["if (false)", "if (false)"], 'orders mix'),
    'by name, a reset does not reach the engine':
        (M, "f'        if (fnxg_{top}_reset(fnx_g, {k}) != 0)", "f'        if (0)", 'names'),
    'by name, a write under an active reset is accepted':
        (C, "g->covered(", "0 && g->covered(", 'names'),
}


def one(folder, name):
    file, a, b, what = FAULTS[name]
    d = os.path.join(folder, ''.join(c if c.isalnum() else '_' for c in name))
    rtl = os.path.join(d, 'rtl')
    os.makedirs(rtl)
    for x in os.listdir(os.path.join(K.HERE, '..')):
        if x != 'g1-g2':
            os.symlink(os.path.abspath(os.path.join(K.HERE, '..', x)), os.path.join(rtl, x))
    shutil.copytree(K.G12, os.path.join(rtl, 'g1-g2'), ignore=shutil.ignore_patterns('__pycache__', 'chip', 'risultati', 'cases'))
    p = os.path.join(rtl, 'g1-g2', file)
    text = open(p).read()
    for old, new in [(a, b)] if isinstance(a, str) else zip(a, b):
        if text.count(old) != 1:
            return f'WRONG {name}: its text is {text.count(old)} times in {file}'
        text = text.replace(old, new)
    with open(p, 'w') as fh:
        fh.write(text)
    env = {**os.environ, 'FNX_G12': os.path.join(rtl, 'g1-g2')}
    if what.startswith('eval'):
        r = subprocess.run([sys.executable, '-I', os.path.join(K.HERE, 'prova_eval.py'), os.path.join(d, 'run'), what.split()[1]], env=env, capture_output=True, text=True)
        rows = [x for x in r.stdout.split('\n') if x.startswith('WRONG')]
        return f'seen: {name}: {rows[0][:200]}' if rows else f'WRONG {name}: not seen; {r.stdout[-300:]}{r.stderr[-300:]}'
    if what.startswith('orders'):
        r = subprocess.run([sys.executable, '-I', os.path.join(K.HERE, 'prova_orders.py'), os.path.join(d, 'run'), '300', what.split()[1]], env=env,
                           capture_output=True, text=True)
        rows = [x for x in r.stdout.split('\n') if x.startswith('WRONG')]
        return f'seen: {name}: {rows[0][:300]}' if rows else f'WRONG {name}: not seen; {r.stdout[-300:]}{r.stderr[-300:]}'
    if what == 'names':
        r = subprocess.run([sys.executable, '-I', os.path.join(K.HERE, 'fuzz_multi.py'), os.path.join(d, 'run'), NAMES, '200', 'names'], env=env,
                           capture_output=True, text=True)
        rows = [x for x in r.stdout.split('\n') if x.startswith('WRONG')]
        return f'seen: {name}: {rows[0][:200]}' if rows else f'WRONG {name}: not seen; {r.stdout[-300:]}{r.stderr[-300:]}'
    r = subprocess.run([sys.executable, '-I', os.path.join(K.HERE, 'prova_forms.py'), os.path.join(d, 'run'), what], env=env, capture_output=True, text=True)
    rows = {x.split()[1]: x for x in r.stdout.split('\n') if x.startswith('WRONG')}
    missed = [x for x in what.split(',') if x not in rows]
    if missed:
        return f'WRONG {name}: not seen by {missed}; {r.stdout[-300:]}{r.stderr[-300:]}'
    return f'seen: {name}: ' + '; '.join(rows[x][6:150] for x in what.split(','))


NAMES = '1:2'       # chips of fuzz_multi.py with registers with an asynchronous reset, read and written by name


def main(folder, only=''):
    names = only.split(',') if only else list(FAULTS)
    with cf.ThreadPoolExecutor(3) as pool:
        rows = []
        for x in pool.map(lambda n: one(folder, n), names):
            print(x, flush=True)
            rows.append(x)
    bad = sum(x.startswith('WRONG') for x in rows)
    print(f'total: {len(rows)} faults, {len(rows) - bad} seen')
    return int(bad > 0)


if __name__ == '__main__':
    K.main(main)
