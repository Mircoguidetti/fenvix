"""Prove dei guasti di T10 (DEBUG-A.md §3): ogni guasto deve fermare la prova. PicoRV32 (prove 1, 3, 4, 5 e 6, porta invertita) e Rocket
piccolo (prova 2). Uso: python3 test_debug_a.py [--rocket] (cartelle di lavoro in /tmp/test_debug_a)."""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
import debug_a as D  # noqa: E402

LAVORO = '/tmp/test_debug_a'
N, W = 12000, 1024
CICLO_INGRESSO = 11497          # primo ciclo con mem_ready = 1 nella seconda metà della finestra (revisore giro 2)
INTERNO = 'icache_tag_array_rw6946_ind_d0'


def controlla(nome, errori, deve_fermarsi):
    ok = bool(errori) == deve_fermarsi
    print(f'{"OK " if ok else "NO "} {nome}: {"fermata" if errori else "passata"}'
          + (f' ({errori[0][:150]})' if errori else ''))
    return ok


def pico():
    lav = os.path.join(LAVORO, 'pico')
    os.makedirs(lav, exist_ok=True)
    _r, err, c = D.prova('pico', lav, N, W)
    esiti = [controlla('senza guasto', err, False)]
    ing = c['ingressi'][CICLO_INGRESSO - (N - W)]
    if ing['mem_ready'] != 1 or CICLO_INGRESSO < N - W // 2:
        raise SystemExit(f'condizione della prova 3 non vale: mem_ready {ing["mem_ready"]} al ciclo {CICLO_INGRESSO}')
    for g in (('fotografia',), ('ingresso', CICLO_INGRESSO, 'mem_rdata'), ('perdi', 'TOP.picorv32.reg_pc'),
              ('sposta',), ('porta', 'TOP.picorv32.trap')):
        _r, err, _c = D.prova('pico', lav, N, W, g, c['pronto'], c['programma'], c['tracce'])
        esiti.append(controlla(f'guasto {g}', err, True))
    return esiti


def rocket():
    lav = os.path.join(LAVORO, 'piccolo')
    os.makedirs(lav, exist_ok=True)
    n = 10000
    _r, err, c = D.prova('piccolo', lav, n, W)
    esiti = [controlla('Rocket piccolo senza guasto', err, False)]
    _r, err, _c = D.prova('piccolo', lav, n, W, ('interno', INTERNO), c['pronto'], c['programma'], c['tracce'])
    esiti.append(controlla(f'guasto interno {INTERNO}', err, True))
    # il guasto deve fermarsi sul confronto con Verilator, non sui controlli di stato (revisore giro 2)
    print('   errori:', [e[:100] for e in err])
    solo_onde = bool(err) and all('bit stretti' in e for e in err)
    print(f'{"OK " if solo_onde else "NO "} guasto interno visto solo dal confronto con Verilator')
    esiti.append(solo_onde)
    return esiti


if __name__ == '__main__':
    esiti = rocket() if '--rocket' in sys.argv else pico()
    print('TUTTE PASSATE' if all(esiti) else 'QUALCUNA FALLITA')
    sys.exit(0 if all(esiti) else 1)
