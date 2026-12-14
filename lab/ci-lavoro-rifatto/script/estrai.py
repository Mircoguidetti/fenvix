#!/usr/bin/env python3
"""Estrae da GHALogs (runs.json.gz, Zenodo 14796970) una riga per job:
inizio e fine del job (secondi, dal primo e ultimo passo), repo, workflow, run_id, attempt, evento, esito del run, head_sha, tree_id, data, nome job,
secondi totali (somma dei passi) e secondi per categoria di passo.
Uso: python3 estrai.py runs.json.gz > jobs.tsv"""
import gzip, json, re, sys

DEPS = re.compile(r'\b(pip3? install|python -m pip install|pip-sync|poetry install|uv (sync|pip)|conda (install|env)|mamba|'
                  r'npm (ci|install|i)\b|yarn( install)?\s*$|yarn install|pnpm (i|install)|bun install|bundle install|gem install|'
                  r'apt(-get)? (update|install)|brew install|choco install|go mod download|cargo fetch|composer install|'
                  r'dotnet restore|nuget restore|mvn .*dependency:|pod install|vcpkg install|rustup)', re.M)
SETUP_ACTIONS = ('checkout', 'cache', 'restore', 'setup-', 'download-artifact', 'install', 'toolchain', 'login')
UPLOAD_ACTIONS = ('upload', 'codecov', 'deploy', 'publish', 'release', 'pages', 'coveralls', 'comment', 'label')

def categoria(s):
    if s.get('type') == 'action':
        a = (s.get('action') or '').lower()
        if any(k in a for k in UPLOAD_ACTIONS): return 'pubblica'
        if any(k in a for k in SETUP_ACTIONS): return 'prepara'
        return 'lavoro'          # azioni che compilano, testano, lint, docker build...
    code = s.get('code') or ''
    if DEPS.search(code) and len(code.strip().splitlines()) <= 3: return 'dipendenze'
    return 'lavoro'

CAT = ['prepara', 'dipendenze', 'lavoro', 'pubblica']
from datetime import datetime
def ts(x):
    try: return datetime.strptime(x[:19], '%Y-%m-%d %H:%M:%S').timestamp()
    except Exception: return None
print('\t'.join(['inizio_job', 'fine_job', 'repo', 'workflow', 'run_id', 'attempt', 'evento', 'esito', 'head_sha', 'tree_id', 'creato', 'job',
                 'sec_tot'] + ['sec_' + c for c in CAT]))
with gzip.open(sys.argv[1], 'rt') as f:
    for riga in f:
        try: r = json.loads(riga)
        except Exception: continue
        m = r.get('metadata') or {}
        hc = m.get('head_commit') or {}
        for li in r.get('log_insights') or []:
            tot = {c: 0.0 for c in CAT}; ini = None; fin = None
            for s in li.get('steps') or []:
                try: d = float(s.get('duration_sec') or 0)
                except Exception: d = 0.0
                if d < 0 or d > 6 * 3600: continue
                tot[categoria(s)] += d
                t0 = ts(s.get('start_date') or '')
                if t0 is not None:
                    ini = t0 if ini is None else min(ini, t0)
                    fin = t0 + d if fin is None else max(fin, t0 + d)
            job = re.sub(r'^\d+_', '', li.get('file', '')).replace('\t', ' ')
            job = re.sub(r'\.txt$', '', job)
            print('\t'.join(str(x) for x in [ini, fin, r.get('repository_name'), r.get('workflow_path'), m.get('id'), r.get('run_attempt'),
                  m.get('event'), m.get('conclusion'), m.get('head_sha'), hc.get('tree_id'), m.get('created_at'), job,
                  round(sum(tot.values()), 2)] + [round(tot[c], 2) for c in CAT]))
