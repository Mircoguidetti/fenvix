#!/usr/bin/env python3
"""Keeps the logs of a run of small-cl-faults.yml: GitHub can lose them (on 28/12/2026 it had none of the runs of before). Each part that has ended is written once in FOLDER, as
<part>-<job>.log, without the times and the steps before the test; what is there is not asked again. Then a line for each part that has ended, and how many are missing. Not 0 if a log cannot be read.
Usage: collect.py RUN FOLDER          needs `gh`; reads only"""
import json
import os
import re
import subprocess
import sys

REPO = 'repos/mircoguidetti/fenvix/actions'
END = re.compile(r'^(part \d+/\d+ done: \d+ bits of \d+, \d+ not seen(, only some names or programs)?|\d+ faults of \d+, part \d+/\d+: .*; missed by some program: \d+)$')


def api(path):
    r = subprocess.run(['gh', 'api', path], capture_output=True, text=True)
    if r.returncode:
        raise OSError(f'{path}: {r.stderr[-300:].strip()}')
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
    left = whole = lost = 0
    for j in sorted(jobs, key=lambda j: [int(x) if x.isdigit() else x for x in re.split(r'(\d+)', j['name'])]):
        if j['name'] == 'parts':
            continue
        if j['status'] != 'completed':
            left += 1
            continue
        path = os.path.join(folder, re.sub(r'[^a-z0-9]+', '-', re.sub(r'--processes \d+ --part ', '', j['name'])).strip('-') + f'-{j["id"]}.log')
        old = open(path, encoding='utf-8').read() if os.path.exists(path) else ''
        if not any(END.match(x) for x in old.splitlines()):                         # one with no end is asked again: the answer may have been cut
            try:
                text = api(f'{REPO}/jobs/{j["id"]}/logs')
            except OSError as x:                                                    # this one is lost: the others are kept all the same
                lost += 1
                print(f'{j["conclusion"]:9} {j["name"]}: NO LOG: {x}')
                continue
            lines = [re.sub(r'^\ufeff?\S+Z ', '', x) for x in text.splitlines()]
            last = next((i for i, x in enumerate(lines) if x.startswith('Post job cleanup')), len(lines))
            first = max((i for i, x in enumerate(lines[:last]) if x.startswith('##[endgroup]')), default=0)
            head = f'# run {run}, commit {j["head_sha"]}, job {j["id"]}: {j["name"]}: {j["conclusion"]}, {j["started_at"]} - {j["completed_at"]}'
            text = '\n'.join([head, *lines[first + 1:last]]) + '\n'
            if len(text) > len(old) or any(END.match(x) for x in text.splitlines()):
                with open(path + '.new', 'w', encoding='utf-8') as f:
                    f.write(text)
                os.replace(path + '.new', path)
        text = open(path, encoding='utf-8').read().splitlines()
        end = next((x for x in text if END.match(x)), '')
        whole += bool(end)
        print(f'{j["conclusion"]:9} {j["name"]}: {end or "IT HAS NO END: to do again"}')
    print(f'{whole} parts whole, {left} not ended yet, {lost} without a log, of {len(jobs) - 1}')
    return bool(lost)


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:]) if len(sys.argv) == 3 else __doc__)
