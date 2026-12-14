"""Rigioca le traiettorie OpenHands nelle sandbox (prova 18): un processo, un thread per sandbox.

Gira con il Python del runtime (/opt/ohrt/env/bin/python), perché usa le funzioni di OpenHands 0.62.0:
le chiamate ai tool della traccia diventano azioni con `response_to_actions` (CodeActAgent) e vanno al server delle
azioni dentro il container con POST /execute_action, come fa il client di OpenHands.
Un solo processo (revisione del codice): gli import di litellm/openhands costano circa 340 MiB e 3,5 s di CPU, una
volta sola e prima dell'inizio della misura (il processo scrive PRONTO e aspetta il file VIA).

Per ogni passo della traccia:
  1. attesa del modello: sleep di scala * (TTFT + token/velocita'); token = caratteri / 4.
     Manda al regolatore (socket unix, datagrammi non bloccanti: un datagramma perso si conta, non blocca):
       "attesa <id>"     all'inizio dell'attesa;
       "preavviso <id>"  quando mancano scala * token_argomenti / velocita' secondi alla fine;
       "tool <id>"       alla fine dell'attesa, subito prima del tool;
       "fine <id>"       dopo l'ultimo passo.
     <id> = instance_id, la stessa chiave di sandbox.json.
  2. tool: ogni azione al server; si misura il tempo dall'invio alla risposta e si leggono prima e dopo i contatori
     del cgroup della sandbox.
Alla fine scrive un JSON per traiettoria.

Uso: rigioca.py LAVORO.json SOCKET_REGOLATORE SCALA CARTELLA_USCITA FILE_PRONTO FILE_VIA
LAVORO.json: [{"indice": i, "instance_id": ..., "url": "http://ip:8000", "mem": "/sys/fs/cgroup/memory/docker/<id>"}]
"""
import json
import os
import socket
import sys
import threading
import time

import requests
from litellm import ModelResponse

from openhands.agenthub.codeact_agent.function_calling import response_to_actions
from openhands.events.action import AgentFinishAction, AgentThinkAction
from openhands.events.serialization import event_to_dict

QUI = os.path.dirname(os.path.abspath(__file__))
TRAIETTORIE = os.path.join(QUI, '..', 'dati', 'traiettorie.json')
TTFT_S = 1.29          # DeepSeek V4 Flash sul servizio DeepSeek, artificialanalysis.ai (letto il 14/12/2026)
TOKEN_S = 98.8         # stessa fonte
CAR_PER_TOKEN = 4.0    # stima, non misurata su questo tokenizer
TIMEOUT_PREDEFINITO = 120  # sandbox.timeout di OpenHands, usato dal client quando l'azione non ha timeout
TETTO_S = 180              # limite del banco per un'azione


def tempi_attesa(passo, scala):
    """(attesa_s, preavviso_s) di un passo."""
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


class Segnali:
    def __init__(self, percorso):
        self.p = percorso
        self.s = socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM)
        self.persi = 0
        self.lock = threading.Lock()

    def manda(self, ev, iid):
        try:
            self.s.sendto(f'{ev} {iid}'.encode(), socket.MSG_DONTWAIT, self.p)
        except OSError:
            with self.lock:
                self.persi += 1


def scrivi_json(percorso, dati):
    """Scrittura atomica: banco.py vede il file solo quando e' completo."""
    tmp = percorso + '.tmp'
    with open(tmp, 'w') as f:
        json.dump(dati, f, indent=1)
    os.replace(tmp, percorso)


def rigioca(tr, lav, segnali, scala, uscita):
    iid, url, cg = lav['instance_id'], lav['url'], lav['mem']
    sess = requests.Session()
    sess.trust_env = False  # niente proxy verso il container
    passi = []
    t_inizio = time.time()
    for n, passo in enumerate(tr['passi']):
        attesa, preavviso = tempi_attesa(passo, scala)
        t0 = time.time()
        segnali.manda('attesa', iid)
        time.sleep(max(0.0, attesa - preavviso))
        segnali.manda('preavviso', iid)
        time.sleep(max(0.0, t0 + attesa - time.time()))
        segnali.manda('tool', iid)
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
                r['http'] = risp.status_code
                oss = risp.json()
                r['osservazione'] = oss.get('observation')
                ext = oss.get('extras') or {}
                md = ext.get('metadata') or {}
                r['exit_code'] = md.get('exit_code', ext.get('exit_code'))
                r['lunghezza_uscita'] = len(oss.get('content') or '')
                if risp.status_code != 200 or r['osservazione'] == 'error':
                    r['errore'] = f'http {risp.status_code} osservazione {r["osservazione"]}: ' + \
                        str(oss.get('content') or oss.get('detail'))[:200]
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
    segnali.manda('fine', iid)
    t_fine = time.time()
    scrivi_json(uscita, {'instance_id': iid, 'scala': scala, 't_inizio': t_inizio, 't_fine': t_fine,
                         'durata_s': t_fine - t_inizio, 'passi': passi})


def main():
    lavoro_p, sock_path, scala, cartella, pronto, via = sys.argv[1:]
    scala = float(scala)
    trs = json.load(open(TRAIETTORIE))
    lavoro = json.load(open(lavoro_p))
    segnali = Segnali(sock_path)
    errori = {}

    def esegui(lav):
        try:
            rigioca(trs[lav['indice']], lav, segnali, scala,
                    os.path.join(cartella, f'passi_{lav["instance_id"]}.json'))
        except Exception as e:  # il thread muore: si scrive; banco.py chiude la sandbox quando vede questo file
            errori[lav['instance_id']] = repr(e)[:500]
            segnali.manda('fine', lav['instance_id'])
            scrivi_json(os.path.join(cartella, f'errore_{lav["instance_id"]}.json'), {'errore': repr(e)[:500]})

    open(pronto, 'w').close()
    while not os.path.exists(via):
        time.sleep(0.05)
    ths = [threading.Thread(target=esegui, args=(lav,)) for lav in lavoro]
    for t in ths:
        t.start()
    for t in ths:
        t.join()
    scrivi_json(os.path.join(cartella, 'rigioca.json'), {'segnali_persi': segnali.persi, 'errori_thread': errori})


if __name__ == '__main__':
    main()
