#!/usr/bin/env python3
"""The outcome of every line of the runs on GitHub, read from their logs, in results/github-runs.txt: the logs go away after some months, or sooner
(on 28/12/2026 GitHub had none of the runs of before). The runs asked for are added to the file, or take the place of what it says of them; the others stay.   collect.py RUN [RUN ...]
For each job: how it ended, and the last lines of its test that tell the result. Needs `gh`; reads only."""
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LIST = os.path.join(HERE, '..', 'results', 'github-runs.txt')
REPO = 'repos/mircoguidetti/fenvix/actions'
TELLS = re.compile(r'^(ALL |NOT PASSED|NOT SEEN|WRONG|MISSED|MALE|TUTT|FALLITE|NON PRES|ESCAPED|\d+ (of|su) \d+|.*\b(AS THEY MUST BE|AS IT SHOULD BE|casi|presi|caught|guasti)\b)')


def api(path):
    return subprocess.run(['gh', 'api', path], capture_output=True, text=True, check=True).stdout


def main(runs):
    with open(LIST, encoding='utf-8') as f:
        top, *old = re.split(r'\n(?=\n== run )', f.read().rstrip('\n'))
    known = {re.match(r'\n== run (\d+)', x)[1]: x for x in old}
    for run in runs:
        out = []
        head = json.loads(api(f'{REPO}/runs/{run}'))
        pages = [json.loads(api(f'{REPO}/runs/{run}/jobs?per_page=100&page={n}')) for n in (1, 2, 3)]
        jobs = [j for x in pages for j in x['jobs']]
        if not jobs or len(jobs) != pages[0]['total_count']:
            raise SystemExit(f'run {run}: {len(jobs)} jobs read of {pages[0]["total_count"]}. Nothing is written')
        jobs = [j for j in jobs if j['name'] != 'tools']
        if not jobs:                                                                     # started again, and still at the tools
            raise SystemExit(f'run {run}: no test yet. Nothing is written')
        ended = [j['conclusion'] or j['status'] for j in jobs]
        out.append(f'\n== run {run}, commit {head["head_sha"][:9]}: ' + ', '.join(f'{ended.count(x)} {x}' for x in sorted(set(ended), reverse=True)))
        for j in sorted(jobs, key=lambda j: j['name']):
            out.append(f'{j["conclusion"] or j["status"]:8} {j["name"]}')
            if j['status'] != 'completed' or not j['steps']:                             # stopped before it had a machine: no log
                continue
            lines = [re.sub(r'^\S+Z ', '', x) for x in api(f'{REPO}/jobs/{j["id"]}/logs').splitlines()]
            first = max((i for i, x in enumerate(lines) if x.startswith('ngroup') or 'model name' in x), default=0)
            end = next((i for i, x in enumerate(lines) if x.startswith('Post job cleanup')), len(lines))
            body = [x for x in lines[first + 1:end] if x.strip() and not x.startswith('##[')]
            told = [x for x in body if TELLS.match(x)]
            wrong = [x for x in told if x.startswith(('WRONG', 'MISSED', 'MALE', 'NOT SEEN', 'NON PRES'))][:4]
            out += [f'           {x[:230]}' for x in [*wrong, *[x for x in told[-2:] if x not in wrong]] or body[-1:]]
        known[run] = '\n'.join(out)
    with open(LIST, 'w', encoding='utf-8') as f:
        f.write('\n'.join([top, *known.values()]) + '\n')


if __name__ == '__main__':
    main(sys.argv[1:]) if sys.argv[1:] else sys.exit(__doc__)
