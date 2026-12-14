"""Rigioca una traiettoria OpenHands in una sandbox (prova 18).

Gira con il Python del runtime (/opt/ohrt/env/bin/python), perché usa le funzioni di OpenHands 0.62.0:
le chiamate ai tool della traccia diventano azioni con `response_to_actions` (CodeActAgent) e vanno al server delle
azioni dentro il container con POST /execute_action, come fa il client di OpenHands.

Per ogni passo della traccia:
  1. attesa del modello: sleep di scala * (TTFT + token/velocita'); token = caratteri / 4.
     Manda al regolatore (socket unix, datagrammi, non blocca):
       "attesa <sb>"     all'inizio dell'attesa;
       "preavviso <sb>"  quando mancano scala * token_argomenti / velocita' secondi alla fine (il modello sta
                         scrivendo gli argomenti del tool);
       "tool <sb>"       alla fine dell'attesa, subito prima del tool.
  2. tool: ogni azione al server; si misura il tempo dall'invio alla risposta e si leggono prima e dopo i contatori
     del cgroup della sandbox (fault maggiori, refault).
Alla fine scrive un JSON con i passi.

Uso: rigioca.py TRAIETTORIE.json INDICE URL_SERVER CGROUP_MEMORIA SOCKET_REGOLATORE SCALA USCITA.json
"""
import json
import os
import socket
import sys
import time

import requests
from litellm import ModelResponse

from openhands.agenthub.codeact_agent.function_calling import response_to_actions
from openhands.events.action import AgentFinishAction, AgentThinkAction
from openhands.events.serialization import event_to_dict

TTFT_S = 1.29          # DeepSeek V4 Flash sul servizio DeepSeek, artificialanalysis.ai (letto il 14/12/2026)
TOKEN_S = 98.8         # stessa fonte
CAR_PER_TOKEN = 4.0    # stima, non misurata su questo tokenizer
TIMEOUT_PREDEFINITO = 120  # sandbox.timeout di OpenHands, usato dal client quando l'azione non ha timeout
TETTO_S = 180              # limite del banco per un'azione


def tempi_attesa(passo, scala):
    """(attesa_s, preavviso_s) di un passo: funzione pura, provata in test_banco.py."""
    car = passo['car_ragionamento'] + passo['car_testo'] + passo['car_argomenti']
    attesa = scala * (TTFT_S + car / CAR_PER_TOKEN / TOKEN_S)
    preavviso = min(attesa, scala * passo['car_argomenti'] / CAR_PER_TOKEN / TOKEN_S)
    return attesa, preavviso


def contatori(cg):
    v = {}
    with open(cg + '/memory.stat') as f:
        for riga in f:
            k, x = riga.split()
            if k in ('total_pgmajfault', 'total_workingset_refault_anon', 'total_workingset_refault_file',
                     'total_swap', 'total_rss', 'total_cache'):
                v[k] = int(x)
    return v


def azioni_del_passo(passo, n):
    """Ricostruisce la risposta del modello e la converte in azioni con il codice di OpenHands."""
    tcs = [{'id': f'call_{n}_{i}', 'type': 'function',
            'function': {'name': t['nome'], 'arguments': json.dumps(t['argomenti'])}}
           for i, t in enumerate(passo['tool'])]
    risposta = ModelResponse(choices=[{'index': 0, 'finish_reason': 'tool_calls',
                                       'message': {'role': 'assistant', 'content': '', 'tool_calls': tcs}}])
    return response_to_actions(risposta)


def main():
    tr_path, indice, url, cg, sock_path, scala, uscita = sys.argv[1:]
    scala = float(scala)
    tr = json.load(open(tr_path))[int(indice)]
    sb = os.path.basename(cg)
    s = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)

    def segnale(msg):
        try:
            s.sendto(f'{msg} {sb}'.encode(), sock_path)
        except OSError:
            pass

    sess = requests.Session()
    sess.trust_env = False  # niente proxy verso il container
    passi = []
    t_inizio = time.time()
    for n, passo in enumerate(tr['passi']):
        attesa, preavviso = tempi_attesa(passo, scala)
        t0 = time.time()
        segnale('attesa')
        time.sleep(max(0.0, attesa - preavviso))
        segnale('preavviso')
        time.sleep(max(0.0, t0 + attesa - time.time()))
        segnale('tool')
        rec = {'n': n, 'attesa_s': attesa, 'preavviso_s': preavviso, 'azioni': []}
        try:
            azioni = azioni_del_passo(passo, n)
        except Exception as e:  # argomenti che OpenHands rifiuta: il passo non esegue niente, si scrive
            rec['errore_conversione'] = repr(e)[:300]
            azioni = []
        fine = False
        for a in azioni:
            if isinstance(a, AgentFinishAction):
                fine = True
                continue
            if isinstance(a, AgentThinkAction):
                continue
            if a.timeout is None:
                a.set_hard_timeout(TIMEOUT_PREDEFINITO, blocking=False)
            a.set_hard_timeout(min(a.timeout, TETTO_S), blocking=getattr(a, 'blocking', False))
            c0 = contatori(cg)
            ta = time.time()
            r = {'tipo': type(a).__name__}
            try:
                risp = sess.post(f'{url}/execute_action', json={'action': event_to_dict(a)}, timeout=TETTO_S + 30)
                oss = risp.json()
                r['http'] = risp.status_code
                r['osservazione'] = oss.get('observation')
                ext = oss.get('extras') or {}
                md = ext.get('metadata') or {}
                r['exit_code'] = md.get('exit_code', ext.get('exit_code'))
                r['lunghezza_uscita'] = len(oss.get('content') or '')
            except Exception as e:
                r['errore'] = repr(e)[:300]
            r['durata_s'] = time.time() - ta
            c1 = contatori(cg)
            for k in ('total_pgmajfault', 'total_workingset_refault_anon', 'total_workingset_refault_file'):
                r['d_' + k[6:]] = c1[k] - c0[k]
            r['rss_prima'] = c0['total_rss']
            r['swap_prima'] = c0['total_swap']
            r['cache_prima'] = c0['total_cache']
            rec['azioni'].append(r)
        rec['t_fine'] = time.time() - t_inizio
        passi.append(rec)
        if fine:
            break
    segnale('fine')
    json.dump({'instance_id': tr['instance_id'], 'scala': scala, 't_inizio': t_inizio,
               'durata_s': time.time() - t_inizio, 'passi': passi}, open(uscita, 'w'), indent=1)


if __name__ == '__main__':
    main()
