"""Prova a mano di risveglio.py sul caso casi/ko.fir: f è SPENTA in [20, 40] (f|o = 0), ma il contatore di f arriva
a 200 più tardi e f|o diventa 1: risveglio a un ciclo noto, rifatto qui con l'interprete. Poi: niente risveglio se si
corre meno; guadagno_ritorno nei casi limite; trova_rom/metti_rom su un .fnx finto.
Uso: python3 test_risveglio.py   (serve firtool: source /home/claude/strumenti/ambiente.sh)
"""
import os
import struct
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import knockout as KO  # noqa: E402
import risveglio as R  # noqa: E402
import test_knockout  # noqa: E402


def main():
    with tempfile.TemporaryDirectory() as d:
        f, m = test_knockout.prepara(d)
    N, K = 40, 20
    tr = KO.traccia(f, m, N, K)
    S, _t, _s = KO.spente(m, tr)
    cost, _ = KO.costanti_di(f, m, S, tr)
    porte = R.porte_costanti(f, m, S, cost)
    assert [(p, ch, c) for p, ch, _v, c in porte] == [('f', 'f|o', 0)], porte
    # ciclo in cui z (= f.o) diventa 1, dall'interprete
    it = KO.interprete.Interprete(f, 'generato')
    atteso = None
    for k in range(1000):
        it.imposta({'reset': KO.reset(k)})
        if it.valuta()['z'] == 1:
            atteso = atteso if atteso is not None else k
        it.fronte()
    assert atteso is not None and atteso > N, atteso
    x = R.corsa(f, porte, 1000, K, fine=False)
    assert x['sveglie']['f']['primo'] == atteso and x['sveglie']['f']['cicli'] > 0, (x, atteso)
    y = R.corsa(f, porte, atteso - 1, K, fine=False)
    assert y['sveglie'] == {} and y['ultimo_diverso'] is None, y
    # i cicli prima di K (reset) non contano come risveglio ma contano in ultimo_diverso se diversi
    z = R.corsa(f, porte, atteso - 1, 0, fine=False)
    assert z['sveglie'] == {}, z
    print(f'risveglio di f al ciclo {atteso}, come l\'interprete; nessun risveglio prima')
    # guadagno_ritorno: mai sveglio -> rapporto pieno dopo K_S; sveglio a K_S -> sotto 1
    g0 = R.guadagno_ritorno(10000, 0, None, 1000, 0, 14.0, 11.0)
    assert abs(g0 - 14 / 11) < 1e-12, g0
    g1 = R.guadagno_ritorno(10000, 100, 100, 1000, 0, 14.0, 11.0)
    assert abs(g1 - 1.0) < 1e-12, g1                     # spreco = min(P, 0) + 0 = 0, tutto intero
    g2 = R.guadagno_ritorno(10000, 100, 5100, 1000, 1000, 14.0, 11.0)
    costo = 100 * 14 + 5000 * 11 + 2000 * 14 + 4900 * 14
    assert abs(g2 - 10000 * 14 / costo) < 1e-12, g2
    # trova_rom / metti_rom su un .fnx finto: ROM di A (16 byte) + DTB finto, 512 costanti a numeri decrescenti
    rom_a = struct.pack('<QQ', 111, 222)
    dtb = b'\xd0\x0d\xfe\xed' + struct.pack('>I', 12) + b'abcd'
    cont = rom_a + dtb + bytes(4096 - len(rom_a) - len(dtb))
    w = [struct.unpack('<Q', cont[i:i + 8])[0] for i in range(0, 4096, 8)]
    testo = '\n'.join(['%1 = input 1 reset'] + [f'%{1000 - j} = const 64 #{w[j]}' for j in range(512)])
    ids, d2 = R.trova_rom(testo, rom_a)
    assert ids[0] == 1000 and ids[-1] == 489 and d2 == dtb, (ids[0], ids[-1], d2)
    nuovo = R.metti_rom(testo, ids, struct.pack('<Q', 7), dtb)
    assert '%1000 = const 64 #7' in nuovo and nuovo.count('\n') == testo.count('\n'), nuovo[:80]
    w2 = struct.unpack('<Q', dtb[:8])[0]
    assert f'%999 = const 64 #{w2}' in nuovo
    try:
        R.metti_rom(testo, ids, bytes(4096), dtb)
        raise AssertionError('ROM troppo grande non fermata')
    except R.ErroreRisveglio:
        pass
    # valori attesi: il lavoro di A con 48 elementi è quello di fase1 (prova_rocket.controllo_atteso)
    sys.path.insert(0, os.path.join(QUI, '..', 'fase1'))
    from prova_rocket import controllo_atteso
    assert R.lavoro(48) == controllo_atteso() and R.lavoro(200) == controllo_atteso(200)
    # controlla_carichi ferma un carico non valido e un controllo incrociato fallito
    buono = {'valido': True, 'incrocio_ok': True, 'N': 10, 'primo_diverso': None}
    R.controlla_carichi({'carichi': {c: dict(buono) for c in R.CARICHI}})
    for guasto in ({'valido': False}, {'incrocio_ok': False, 'primo_diverso': 5}):
        out = {'carichi': {c: dict(buono) for c in R.CARICHI}}
        out['carichi']['C3'].update(guasto)
        try:
            R.controlla_carichi(out)
            raise AssertionError(f'guasto non fermato: {guasto}')
        except R.ErroreRisveglio:
            pass
    # guadagno_core: conto a mano (24 copie da 11 core contro 19 da 14 con C = 266)
    intero = {'13': {'sta': True, 'vcpl': 3620}, '14': {'sta': True, 'vcpl': 3385}, '10': {'sta': False}}
    spento = {'11': {'sta': True, 'vcpl': 3907}, '10': {'sta': False}}
    assert abs(R.guadagno_core(intero, spento, 266) - (24 / 3907) / (19 / 3385)) < 1e-12
    assert abs(R.guadagno_core(intero, spento) - (1 / (11 * 3907)) / (1 / (13 * 3620))) < 1e-12
    # valori attesi dei carichi: quelli misurati nella corsa (risultati/risveglio.json, MISURATO)
    assert R.atteso('C3') == (R.lavoro(48), 0x330) and R.atteso('C1')[1] == 0x4019999a
    print('test_risveglio: tutto giusto')


if __name__ == '__main__':
    main()
