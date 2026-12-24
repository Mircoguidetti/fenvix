"""Which checks of today's bench were made to fire by the corrupted recordings, and in how many of them both benches said the same.
Usage: python3 -I checks_seen.py results/patches-1.txt results/patches-8.txt      exit 1 if a check never fired in a run that is the same in both"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'uvm', 'pk_agents.svh')).read()
tile, bus = src.split('class pk_slave_monitor')
checks = {}


def pattern(text):          # the text with the numbers taken out by corrupt.sh
    return re.escape(re.sub(r'%0\d+h', 'H', re.sub(r'%0d', 'n', text))).replace('H', '[Hn]')


for side, part, who in (('core', tile, 'core N'), ('bus', bus, '(mem|mmio)')):
    for n, text in re.findall(r'^\s+(\d+):\s+say\(r\.cycle, (?:\$sformatf\()?"([^"]*)"', part, re.M):
        checks[f'{side} {n}: {text}'] = rf'\[PROTOCOL\] {who}: {pattern(text)}(;|$)'
checks['test: requests still open after the end'] = r'\[PROTOCOL\] n requests still open'
for c in 'ABCD':
    checks[f'age, core, channel {c}'] = rf'\[TIMEOUT\] core N: request on channel {c},'
checks['age, bus'] = r'\[TIMEOUT\] (mem|mmio): request on channel A,'
checks['window, core'] = r'\[TRAFFIC\] core N: no request from'
checks['window, bus'] = r'\[TRAFFIC\] (mem|mmio): no request from'
lines = [l.rstrip('\n').rsplit(' | ', 1) for f in sys.argv[1:] for l in open(f) if re.search(r'^[^|]* \| (OK|BAD) \|', l)]
never = 0
for name, p in checks.items():
    hit = [head for head, kinds in lines if re.search(p, kinds)]
    good = sum('| OK |' in h or 'r3_packets SAME' in h for h in hit)
    never += good == 0
    print(f'{name} | fired in {len(hit)} runs, the packets say the same in {good}')
protocol = sum(not k.startswith(('age', 'window')) for k in checks)
print(f'{protocol} protocol checks, {len(checks) - protocol} ages and windows; never seen the same: {never}')
quiet = sum('| OK |' in h and not kinds.strip() for h, kinds in lines)
print(f'{len(lines)} runs, {sum("| OK |" in h for h, _ in lines)} the same; in {quiet} of these no error at all')
sys.exit(never > 0)
