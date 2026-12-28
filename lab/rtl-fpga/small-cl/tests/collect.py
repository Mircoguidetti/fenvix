#!/usr/bin/env python3
"""Keeps the logs of a run of small-cl-faults.yml: GitHub can lose them (on 28/12/2026 it had none of the runs of before). Each part that has ended is written once in FOLDER, as
<part>-<job>.log, without the times and the steps before the test; what is there is not asked again. Then a line for each part that has ended, and how many are missing.
Usage: collect.py RUN FOLDER          needs `gh`; reads only"""
import json
import os
import re
import subprocess
import sys

REPO = 'repos/mircoguidetti/fenvix/actions'
END = re.compile(r'^(part \d+/\d+ done:.*|\d+ faults of \d+, part .*)$')


def api(path):
    r = subprocess.run(['gh', 'api', path], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f'{path}: {r.stderr[-300:]}')
    return r.stdout


def main(run, folder):
    os.makedirs(folder, exist_ok=True)
    jobs, n = [], 1
    while True:
        page = json.loads(api(f'{REPO}/runs/{run}/jobs?per_page=100&page={n}'))
        jobs, n = jobs + page['jobs'], n + 1
        if len(jobs) >= page['total_count'] or not page['jobs']:
            break
    if len(jobs) != page['total_count']:
        raise SystemExit(f'{len(jobs)} jobs read of {page["total_count"]}')
    left = whole = 0
    for j in sorted(jobs, key=lambda j: [int(x) if x.isdigit() else x for x in re.split(r'(\d+)', j['name'])]):
        if j['name'] == 'parts':
            continue
        if j['status'] != 'completed':
            left += 1
            continue
        path = os.path.join(folder, re.sub(r'[^a-z0-9]+', '-', re.sub(r'--processes \d+ --part ', '', j['name'])).strip('-') + f'-{j["id"]}.log')
        if not os.path.exists(path):
            lines = [re.sub(r'^\ufeff?\S+Z ', '', x) for x in api(f'{REPO}/jobs/{j["id"]}/logs').splitlines()]
            first = max((i for i, x in enumerate(lines) if x.startswith('##[endgroup]')), default=0)
            last = next((i for i, x in enumerate(lines) if x.startswith('Post job cleanup')), len(lines))
            first = max((i for i, x in enumerate(lines[:last]) if x.startswith('##[endgroup]')), default=first)
            head = f'# run {run}, commit {j["head_sha"]}, job {j["id"]}: {j["name"]}: {j["conclusion"]}, {j["started_at"]} - {j["completed_at"]}'
            with open(path + '.new', 'w', encoding='utf-8') as f:
                f.write('\n'.join([head, *lines[first + 1:last]]) + '\n')
            os.replace(path + '.new', path)
        text = open(path, encoding='utf-8').read().splitlines()
        end = next((x for x in text if END.match(x)), '')
        whole += bool(end)
        print(f'{j["conclusion"]:9} {j["name"]}: {end or "IT HAS NO END: to do again"}')
    print(f'{whole} parts whole, {left} not ended yet, of {len(jobs) - 1}')


if __name__ == '__main__':
    main(*sys.argv[1:]) if len(sys.argv) == 3 else sys.exit(__doc__)
