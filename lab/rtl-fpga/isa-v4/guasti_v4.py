"""Guasti messi apposta: ognuno rompe UNA regola del contratto nel modello (o nel compilatore di prova) e almeno una
prova di `prove_v4.py` deve fallire. `python3 guasti_v4.py [--processi N] [--parte regole|controlli]`. Un guasto non preso è un errore (uscita 1).

In fondo, un guasto automatico per ogni controllo `esige(...)` del modello tolto uno alla volta: i controlli che nessuna
prova usa vengono elencati, non nascosti."""
import multiprocessing
import os
import re
import signal
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
MODELLO, GENERA = (open(os.path.join(QUI, f), encoding='utf-8').read() for f in ('modello_v4.py', 'genera_v4.py'))
TEMPO = 300                                                     # per una corsa sana ne bastano 60, anche a macchina piena
# (nome, file, testo, testo rotto, ...): una lettera per ogni coppia, m = modello, g = generatore, M = m in ogni posto
GUASTI = [
    ('la zona doppia non alterna', 'm', "return r ^ (j & 1) if", "return r if"),
    ('primo periodo: ultimo stadio non annullato', 'm', "if ultimo and self.j == self.j0:", "if False:"),
    ('primo periodo: LST non annullata', 'm', "ultimo = u or (nome == 'LST' and p.voli == 2)", "ultimo = u"),
    ('annulla anche il secondo periodo', 'm', "if ultimo and self.j == self.j0:", "if ultimo and self.j <= self.j0 + 1:"),
    ('corsa di un Vcycle in più', 'm', "fatto - self.j0 + 1 == self.m.N", "fatto - self.j0 == self.m.N"),
    ('fermata ignorata', 'm', "ferma = self.fermata and self.fermate[fatto & 1] & self.m.maschera", "ferma = False"),
    ('fermata senza maschera', 'm', "self.fermate[fatto & 1] & self.m.maschera", "self.fermate[fatto & 1]"),
    ('fermata letta un Vcycle dopo', 'm', "self.fermate[fatto & 1] & self.m.maschera",
     "(self.fermate[fatto - 1 & 1] or 0) & self.m.maschera"),
    ('la fine del periodo non aspetta la fermata', 'm', "if self.fermata and self.fatto[self.fermata[0]] < fatto:", "if False:"),
    ('la scadenza non aspetta', 'm', "if any(self._manca(i) for i in self.attese.get(self.t, ())) or self._pieno():",
     "if self._pieno():"),
    ('attesa del Vcycle sbagliato', 'm', "serve = self.j - 1 if self.m.p.lotti[i]['tipo'] == 'stato' else self.j",
     "serve = self.j - 2 if self.m.p.lotti[i]['tipo'] == 'stato' else self.j"),
    ('consegna nella copia sbagliata', 'm', "self.K[c][posto][serve & 1] = val", "self.K[c][posto][k & 1] = val"),
    ('stato consegnato prima dell\'apertura', 'm', "            return self.j >= k\n", "            return True\n"),
    ('ingressi consegnati prima dell\'apertura', 'm', "return self.j >= k - 1", "return True"),
    ('cassetta con una copia sola', 'm', "self.K[c][v['posto']][j & 1], 0)", "self.K[c][v['posto']][0], 0)"),
    ('lotti della corsa prima accettati', 'm', "if corsa == g.corsa_n and g.stato != FERMO:", "if g.stato != FERMO:"),
    ('ripartenza dal periodo 0', 'm', "self.j0 = self.j\n", "self.j0 = self.j = self.j & ~1\n"),
    ('voli 1: fermo senza aspettare lo stato', 'm', "if p.voli == 1 and any(", "if False and any("),
    ('fermo con effetti in volo', 'm', "        if self.effetti:\n            return\n", ""),
    ('XSEND con il Vcycle del periodo', 'm', "nome, v, self.j - (1 if ultimo else 0))", "nome, v, self.j)"),
    ('uscite del Vcycle buttato tenute', 'm', "if k < fine}", "}"),
    ('un ingresso in meno', 'm', "j0 + N + p.voli - 2 ", "j0 + N + p.voli - 3 "),
    ('ingressi fermi in una copia sola', 'm', "K[c][posto][:] = [w, w]", "K[c][posto][0] = w"),
    ('stato letto nella copia sbagliata', 'm', "x, j = self.p.registri[nome], self.j\n        v",
     "x, j = self.p.registri[nome], self.j + 1\n        v"),
    ('uscita letta nella copia di j', 'm', "x['parole'], x['w'], self.j - 1)", "x['parole'], x['w'], self.j)"),
    ('deposito senza le copie', 'm', "for posti in [x['padrone']] + x['copie']:\n            self", "for posti in [x['padrone']]:\n            self"),
    ('deposito senza le cassette', 'm', "for i, f, c, posto in self.p.cassette[nome]:\n            self", "for i, f, c, posto in []:\n            self"),
    ('ripristino senza il numero del Vcycle', 'm', "g.j = foto['j']", "pass"),
    ('registro fisico del SEND senza alternanza', 'm', "r = p.fisico(f, core, r, j)", "r = p.fisico(f, core, r, j) if core == c else r"),
    ('un effetto in volo non si vede', 'm', "esige(not da < T < a,", "esige(True,"),
    ('LST: il predicato non conta', 'm', "if cv & 1:", "if True:"),
    ('SEND un ciclo prima', 'm', "scrivi(v['core'], v['rd'], (a, 0), q + 1 - n)", "scrivi(v['core'], v['rd'], (a, 0), q - n)"),
    ('XRCV porta un riporto', 'm', "self.K[c][v['posto']][j & 1], 0)", "self.K[c][v['posto']][j & 1], 1)"),
    ('credito delle FPGA mai esaurito', 'm', "self.m.in_viaggio(i) >= self.m.p.Q", "False"),
    ('credito dell\'host mai esaurito', 'm', "all(self.in_viaggio(i) < p.Q for i in arrivi)", "True"),
    ('apertura della fermata tolta', 'm', "return self.j >= k + self.m.p.voli - 2", "return True"),
    ('un posto solo per la fermata', 'MM', "self.fermate[k & 1]", "self.fermate[0]", "self.fermate[fatto & 1]", "self.fermate[0]"),
    ('una raccolta sola per lotto', 'M', "self.raccolta[k & 1]", "self.raccolta[0]"),
    ('raccolte non azzerate all\'avvio', 'm', "self.raccolta = [{}, {}] ", "self.raccolta = getattr(self, 'raccolta', [{}, {}]) "),
    ('pausa più corta di un ciclo', 'm', "self.hmax = self.NX + self.NY - 2", "self.hmax = self.NX + self.NY - 3"),
    ('scadenza di stato senza X', 'm', "fine + self.X <= self.vcpl + x['scadenza']", "fine <= self.vcpl + x['scadenza']"),
    ('SEND dell\'ultimo stadio senza il + 1', 'm', "t + self.L + h <= self.vcpl", "t + self.L + max(h - 1, 0) <= self.vcpl"),
    ('LLD un ciclo prima', 'm', "(self.M[c][ind], 0), L)", "(self.M[c][ind], 0), L - 1)"),
    ('XRCV un ciclo prima', 'm', "self.K[c][v['posto']][j & 1], 0), L)", "self.K[c][v['posto']][j & 1], 0), L - 1)"),
    ('FPGA ferma che accetta i lotti', 'm', "if corsa == g.corsa_n and g.stato != FERMO:", "if corsa == g.corsa_n:"),
    ('FPGA ferma che non butta i lotti', 'm', "if corsa > g.corsa_n:  ", "if corsa > g.corsa_n or g.stato == FERMO and corsa == g.corsa_n:  "),
    ('lotti nuovi buttati da chi non è ancora partito', 'm', "if corsa > g.corsa_n:  ", "if False:  "),
    ('l\'host non aspetta le uscite', 'm', "while (any(self.mancano_uscite", "while False and (any(self.mancano_uscite"),
    ('regola dell\'host reattivo troppo larga', 'm', "max(usc) <= self.vcpl + min(ing)", "max(usc) <= self.vcpl + min(ing) + 1"),
    ('registri larghi letti male', 'm', "fase)] << 16 * i for i", "fase)] for i"),
    ('ingressi larghi mandati male', 'm', "val[nome] >> 16 * q & M16", "val[nome] & M16"),
    ('deposito di un pezzo che azzera il resto', 'm', "resto | val << x['bit']", "val << x['bit']"),
    ('deposito senza rifare le letture anticipate', 'm', "for d in self.p.derivati:  ", "for d in []:  "),
    ('uscite fuori dalla fotografia', 'm', "in foto['uscite'].items()", "in ()"),
    ('arrivi non azzerati all\'avvio', 'm', "self.fatto = {i: (self.j0 - 1) for",
     "self.fatto = {i: max(self.j0 - 1, min(getattr(self, 'fatto', {}).get(i, -1), self.j0)) for"),
    ('credito che dimentica la corsa prima', 'm', "        self.corsa_n += 1\n", "        self.corsa_n += 1\n        self.transito.clear()\n"),
    ('numeri dei lotti senza il giro', 'm', "return rif + d - (1 << bit if d >> bit - 1 else 0)", "return x"),
    ('zona doppia della pipeline di misura fissa', 'm', "return r < self.core[(f, c)]['Rd']", "return r < 512"),
    ('zona doppia della rete di misura fissa', 'm', "return r < self.rete + self.Rnd", "return r < self.rete + 128"),
    ('SEND porta il riporto', 'm', "(a, 0), q + 1 - n", "(a, ca), q + 1 - n"),
    ('fermata: conta solo il bit 0', 'm', "& self.m.maschera\n", "& self.m.maschera & 1\n"),
    ('deposito: sempre la parola 0 nelle cassette', 'm', "[j & 1] = val >> 16 * i & M16", "[j & 1] = val & M16"),
    ('scontri in y non visti', 'm', "out.append((('y', y * self.NX + x), q))", "pass"),
    ('memorie larghe lette male', 'm', "range(x['base'], x['fine'], n)", "range(x['base'], x['base'] + x['profondita'])"),
    ('memorie larghe scritte male', 'm', "(prima + q) * n", "prima + q"),
    ('derivato con l\'indirizzo fuori che fa il giro', 'm', "[ind] if ind < x['profondita'] else 0)", "[ind % x['profondita']])"),
    ('derivato senza il riporto', 'm', "a[3][0], a[2][1], a[0][1], d.get('tabella')", "a[3][0], 0, 0, d.get('tabella')"),
    ('numero di corsa non scritto al caricamento', 'm', "self.senza_ingressi = self.pronti\n        self._numero_di_corsa()",
     "self.senza_ingressi = self.pronti"),
    ('numero di corsa non scritto al ripristino', 'm', "g.j = foto['j']\n        self._numero_di_corsa()", "g.j = foto['j']"),
    ('pausa lunga NX', 'm', "self.hmax = self.NX + self.NY - 2", "self.hmax = self.NX"),
    ('pausa di un ciclo quando si aspetta la fermata', 'm', "self.fatto[self.fermata[0]] < fatto:\n                    return self._pausa()",
     "self.fatto[self.fermata[0]] < fatto:\n                    return"),
    ('derivati in ordine inverso', 'm', "for d in self.p.derivati:  ", "for d in self.p.derivati[::-1]:  "),
    ('derivati non rifatti se si depositano solo memorie', 'm', "for d in self.p.derivati:  ", "for d in self.p.derivati if registri else []:  "),
    ('il deposito non azzera C', 'm', "= val >> 16 * i & M16, 0\n", "= val >> 16 * i & M16, self.fpga[f].C[c][q]\n"),
    ('due effetti in volo per un ciclo', 'm', "(-1, -1))[1] <= T, f'{dove}: due effetti", "(-1, -1))[1] <= T + 1, f'{dove}: due effetti"),
    ('fermata con V = 1 che scade un periodo dopo', 'm', "fine + self.X <= self.voli * self.vcpl", "fine + self.X <= 2 * self.vcpl"),
    ('letture di memoria: conta solo l\'ultima', 'm', "max(k, self.mletto.get((c, ind), k))", "k"),
    ('scontro modulo VCPL non visto', 'm', "z = (fc[0], chi, q % self.vcpl)", "z = (fc[0], chi, q)"),
    ('il banco vede anche il Vcycle che si butta', 'm', "or not self.uscite_buone(k - 1):", "or False:"),
    ('la fermata all\'host senza maschera', 'm', "not self.parole[k - 1] & self.maschera", "not self.parole[k - 1]"),
    ('la fermata all\'host del Vcycle sbagliato', 'm', "self.parola = self.parole.get(fine - 1)", "self.parola = self.parole.get(fine)"),
    ('pausa di un ciclo quando manca il credito', 'm', "        if any(self._manca(i) for i in self.attese.get(self.t, ())) or self._pieno():\n",
     "        if self._pieno():\n            self.pause += 1\n            return\n        if any(self._manca(i) for i in self.attese.get(self.t, ())):\n"),
    ('ripristino a motore acceso', 'm', "        self.j                                                  # a motore non fermo è un errore\n        self.pronti = self.senza_ingressi ",
     "        self.pronti = self.senza_ingressi "),
    ('passa a motore acceso', 'm', "        self.j                                                  # a motore non fermo è un errore\n        for _ in range(cicli):",
     "        for _ in range(cicli):"),
    ('un SEND può scrivere una costante', 'm', "esige(arr not in self.costanti, f", "esige(nome == 'SEND' or arr not in self.costanti, f"),
    ('un SEND può scrivere un posto singolo nello stadio 0', 'm', "esige(ultimo, f'{dove}: scrive il posto",
     "esige(ultimo or nome == 'SEND', f'{dove}: scrive il posto"),
    ('un SEND può scrivere la copia sbagliata', 'm', "esige(arr[2] & 1 == fase, f", "esige(nome == 'SEND' or arr[2] & 1 == fase, f"),
    ('una LUT può scrivere la copia sbagliata', 'm', "esige(arr[2] & 1 == fase, f", "esige(nome == 'LUT' or arr[2] & 1 == fase, f"),
    ('uscita nella copia sbagliata con V = 1', 'm', "esige(arr[2] & 1 == (base in self.posti_stato), f",
     "esige(base in self.posti_uscita or arr[2] & 1 == 1, f"),
    ('LLD con una LST in volo, se il predicato è 0', 'm', "            self.mvolo[(c, ind)] = T + L\n            if cv & 1:\n",
     "            if cv & 1:\n                self.mvolo[(c, ind)] = T + L\n"),
    ('LST che arriva un ciclo dopo', 'm', "self.effetti[n + L].append(('m', c, ind, b))", "self.effetti[n + L + 1].append(('m', c, ind, b))"),
    ('riporto vecchio di uno stato con ADDC', 'm', "RIPORTO = {'GETC': 'a', 'ADDC': 'c', 'SUBB': 'c'}", "RIPORTO = {'GETC': 'a', 'SUBB': 'c'}"),
    ('riporto vecchio di uno stato con SUBB', 'm', "RIPORTO = {'GETC': 'a', 'ADDC': 'c', 'SUBB': 'c'}", "RIPORTO = {'GETC': 'a', 'ADDC': 'c'}"),
    ('stessa casella nei due stadi', 'm', "esige((fc[0], v['slot']) not in invii, f",
     "esige((fc[0], v['slot']) not in invii or invii[(fc[0], v['slot'])] // self.vcpl != u, f"),
    ('scadenza guardata su un XRCV solo', 'm', "for t in self.letture_cassetta.get(y, ()):", "for t in self.letture_cassetta.get(y, ())[-1:]:"),
    ('fine del periodo senza i salti in y', 'm', "h = self.salti(fc[1], v['core']) + 1", "h = (v['core'] - fc[1]) % self.NX + 1"),
    ('ripristino di un\'uscita: solo la prima parola', 'm', "self._scrivi_posti(self.p.uscite[n]['parole'], v,",
     "self._scrivi_posti(self.p.uscite[n]['parole'][:1], v & M16,"),
    ('deposito di un pezzo senza rifare i derivati', 'm', "for d in self.p.derivati:  ",
     "for d in self.p.derivati if not set(dict(registri)) & set(self.p.pacchi) else []:  "),
    ('numero di corsa a 17 bit', 'm', "BIT_K, BIT_CORSA = 32, 16", "BIT_K, BIT_CORSA = 32, 17"),
    ('numero di Vcycle a 33 bit', 'm', "BIT_K, BIT_CORSA = 32, 16", "BIT_K, BIT_CORSA = 33, 16"),
    ('l\'host smette di mandare appena vede la fermata', 'm', "or not self.uscite_buone(k - 1):",
     "or not self.uscite_buone(k - 1) or p.voli == 2 and self.parole.get(k - 1, 0) & self.maschera:"),
    ('l\'host tiene le parole della corsa prima', 'm', "self.parole = {}  ", "self.parole = getattr(self, 'parole', {})  "),
    ('l\'host accetta la parola di una corsa vecchia', 'm', "                    if valido and x['tipo'] == 'fermata':\n",
     "                    if x['tipo'] == 'fermata':\n                        k = vicino(k, self.k_host, BIT_K)\n"),
    ('ingressi fermi creduti buoni dopo un ripristino', 'm', "        self.pronti = self.senza_ingressi                       # la foto",
     "        pass  # la foto"),
    ('ingressi fermi creduti buoni in una macchina nuova', 'm', "self.pronti = not any(x['tipo'] == 'ingresso' for x in prog.lotti)", "self.pronti = True"),
    ('ingressi fermi creduti buoni dopo una corsa a flusso', 'm', "self.pronti = self.fermi or self.senza_ingressi", "self.pronti = True"),
    ('ingressi fermi scritti solo nel primo lotto', 'm', "        for x in self.p.lotti:\n            if x['tipo'] == 'ingresso':",
     "        for x in [x for x in self.p.lotti if x['tipo'] == 'ingresso'][:1]:\n            if True:"),
    ('LST in una parola di nessuna memoria', 'm', "x['base'] <= ind < x['fine'] for x in p._pez", "ind >= 0 for x in p._pez"),
    ('copie larghe guardate solo nella prima parola', 'm', "for p, q in zip(copia, x['padrone'])), f'{n}: copia e",
     "for p, q in list(zip(copia, x['padrone']))[:1]), f'{n}: copia e"),
    ('copie: guardata solo la prima', 'm', "            for copia in x['copie']:\n                esige(all(base",
     "            for copia in x['copie'][:1]:\n                esige(all(base"),
    ('fermata: contati i lotti senza vedere i doppioni', 'm', "len(f) == self.F + 1 and set(f) == {*range(self.F), 'host'}", "len(f) == self.F + 1"),
    ('uscita con una parte sola delle parole nei lotti', 'm', "in ({0}, {1}), f'uscita", "in ({0}, {1}, {0, 1}), f'uscita"),
    ('derivato con l\'indirizzo in un pezzo rifiutato', 'm', "n = self.pacchi[a[1]]['registro'] if a[1] in self.pacchi else a[1]", "n = a[1]"),
    ('tabella delle funzioni del primo core per tutti', 'm', "p.core[(f, c)]['tabella']), L)", "next(iter(p.core.values()))['tabella']), L)"),
    ('LLD dopo la LST del suo Vcycle con V = 2', 'm', "k - 1) < k, f'{dove}: legge la memoria", "k - 1) < k or p.voli == 2, f'{dove}: legge la memoria"),
    ('uscita riletta nel Vcycle dopo', 'm', "if campo == RIPORTO.get(nome) or base not in p.posti_stato:",
     "if campo == RIPORTO.get(nome) or base not in p.posti_stato | p.posti_uscita:"),
    ('fine del lotto presa dall\'ultima voce', 'm', "fine = max(fine, invii[cas] + self.L)", "fine = invii[cas] + self.L"),
    ('deposito largo: nelle copie solo la parola bassa', 'm', "            self._scrivi_posti(posti, val, j)\n",
     "            self._scrivi_posti(posti, val if posti is x['padrone'] else val & M16, j)\n"),
    ('bit accesi guardati solo nella parola 0 di un\'uscita', 'm', "esige(v >> max(0, self.p.uscite[nome]['w'] - 16 * q) == 0,",
     "esige(q or v >> self.p.uscite[nome]['w'] == 0,"),
    ('al più 15 condizioni', 'm', "<= 16, 'condizioni", "<= 15, 'condizioni"),
    ('uscita scritta due volte rifiutata', 'm', "base not in self.scritti or base not in self.posti_stato,", "base not in self.scritti,"),
    ('stato scritto due volte da due SEND', 'm', "base not in self.scritti or base not in", "base not in self.scritti or nome == 'SEND' or base not in"),
    ('LST nella memoria di un altro core', 'm', "any((x['fpga'], x['core']) == (f, c) and x['base'] <= ind", "any(x['base'] <= ind"),
    ('costante nella zona doppia della rete', 'm', "esige(not self.doppio(*q), f'costante", "esige(q[2] >= self.rete or not self.doppio(*q), f'costante"),
    ('memorie di core diversi con la stessa base rifiutate', 'm', "(z['fpga'], z['core']) != y or ", ""),
    ('ingressi fermi creduti buoni dopo una corsa a flusso da N = 1', 'm', "self.pronti = self.fermi or self.senza_ingressi",
     "self.pronti = self.fermi or self.senza_ingressi or self.pronti and N == 1"),
    ('uscite e stato mai guardati alla fine del Vcycle', 'm', "                self._chiudi(fatto)\n", ""),
    ('uscite e stato guardati solo nell\'ultimo Vcycle', 'm', "                self._chiudi(fatto)\n",
     "                if fatto - self.j0 + 1 == self.m.N:\n                    self._chiudi(fatto)\n"),
    ('uscita mandata mai confrontata', 'm', "                            self.vale('uscita', nome, q, k, v)\n", ""),
    ('uscita mandata: confrontata solo la parola 0', 'm', "self.vale('uscita', nome, q, k, v)", "q or self.vale('uscita', nome, q, k, v)"),
    ('uscita mandata: non confrontata se è una costante', 'm', "self.vale('uscita', nome, q, k, v)",
     "tuple(self.p.uscite[nome]['parole'][q]) in self.p.costanti or self.vale('uscita', nome, q, k, v)"),
    ('bit sopra la larghezza mai guardati durante la corsa', 'm', "esige(v >> max(0, w - 16 * q) == 0,", "esige(True,"),
    ('fine del Vcycle: solo la parola 0 dello stato', 'm', "for q, (g, c, r) in enumerate(posti) if g == f]",
     "for q, (g, c, r) in enumerate(posti) if g == f and q == 0]"),
    ('fine del Vcycle: solo la prima copia', 'm', "[x['padrone'], *x['copie']]", "[x['padrone'], *x['copie'][:1]]"),
    ('fine del Vcycle: solo i posti singoli', 'm', "        for tipo, nome, q, c, r in self.posti_nomi:\n",
     "        for tipo, nome, q, c, r in self.posti_nomi:\n            if self.m.p.doppio(self.f, c, r):\n                continue\n"),
    ('fine del Vcycle: solo la prima corsa', 'm', "                self._chiudi(fatto)\n", "                self.corsa_n > 1 or self._chiudi(fatto)\n"),
    ('fine del Vcycle: non quello della fermata', 'm', "                self._chiudi(fatto)\n",
     "                self.fermata and self.fermate[fatto & 1] & self.m.maschera or self._chiudi(fatto)\n"),
    ('fine del Vcycle: solo la FPGA 0', 'm', "                self._chiudi(fatto)\n", "                self.f or self._chiudi(fatto)\n"),
    ('fine del Vcycle: solo il core 0', 'm', "        for tipo, nome, q, c, r in self.posti_nomi:\n",
     "        for tipo, nome, q, c, r in self.posti_nomi:\n            if c:\n                continue\n"),
    ('fine del Vcycle: bit sopra la larghezza guardati solo per lo stato', 'm', "esige(v >> max(0, w - 16 * q) == 0, f'{nome}: {tipo}",
     "esige(tipo == 'uscita' or v >> max(0, w - 16 * q) == 0, f'{nome}: {tipo}"),
    ('fine del Vcycle: larghezza intera anche per la parola 1', 'm', "esige(v >> max(0, w - 16 * q) == 0, f'{nome}: {tipo}", "esige(v >> w == 0, f'{nome}: {tipo}"),
    ('stato mandato: confrontata solo la prima voce', 'm', "                    self.m.vale('stato', *z['stato'], k, val)\n",
     "                    z is x['voci'][0] and self.m.vale('stato', *z['stato'], k, val)\n"),
    ('stato mandato: confrontata solo la parola 0', 'm', "                    self.m.vale('stato', *z['stato'], k, val)\n",
     "                    z['stato'][1] or self.m.vale('stato', *z['stato'], k, val)\n"),
    ('due lotti di ingresso sullo stesso posto', 'm', "0 <= posto < self.Cp and y not in posti,",
     "0 <= posto < self.Cp and (y not in posti or tipo == 'ingresso'),"),
    ('letture ricordate da una corsa all\'altra', 'm', "self.mscritto, self.mletto = {}, {}  ",
     "self.mscritto, self.mletto = {}, getattr(self, 'mletto', {})  "),
    ('SEND dello stadio 0 oltre la fine del Vcycle', 'm', "esige(t + self.L + h <= self.voli * self.vcpl,", "esige(True,"),
    ('SEND dello stadio 0: un ciclo in meno', 'm', "esige(t + self.L + h <= self.voli * self.vcpl,",
     "esige(t + self.L + h < self.voli * self.vcpl or self.voli == 1,"),
    ('uscite: guardata solo la prima', 'm', "for n, x in p.uscite.items() for q, (g", "for n, x in list(p.uscite.items())[:1] for q, (g"),
    ('stato mandato mai confrontato', 'm', "                    self.m.vale('stato', *z['stato'], k, val)\n", "                    pass\n"),
    ('copie mai confrontate durante la corsa', 'm', "for posti in [x['padrone'], *x['copie']]", "for posti in [x['padrone']]"),
    ('posto di stato singolo scritto da una XRCV nello stadio 0', 'm', "esige(ultimo, f'{dove}: scrive il posto singolo",
     "esige(ultimo or nome == 'XRCV', f'{dove}: scrive il posto singolo"),
    ('posto di stato singolo scritto da una LLD nello stadio 0', 'm', "esige(ultimo, f'{dove}: scrive il posto singolo",
     "esige(ultimo or nome == 'LLD', f'{dove}: scrive il posto singolo"),
    ('riporto vecchio di un\'uscita ammesso', 'm', "base not in p.posti_stato:\n                    esige(quali & chi",
     "base not in p.posti_stato:\n                    esige(quali & chi or base in p.posti_uscita and campo == RIPORTO.get(nome)"),
    ('stato che nessuno scrive: letto solo nel primo Vcycle', 'm', " or base in p.posti_stato and base not in p.scritti", ""),
    ('scadenza di stato: un ciclo in più con V = 1', 'm', "fine + self.X <= self.vcpl + x['scadenza']",
     "fine + self.X <= self.vcpl + x['scadenza'] + (self.voli == 1)"),
    ('derivato con l\'indirizzo uguale alla profondità', 'm', "if ind < x['profondita'] else 0)", "if ind <= x['profondita'] else 0)"),
    ('L = VCPL rifiutato', 'm', "esige(self.L <= self.vcpl", "esige(self.L < self.vcpl"),
    ('condizioni ripetute accettate', 'm', "esige(len(set(self.condizioni)) == len(self.condizioni) <= 16", "esige(len(self.condizioni) <= 16"),
    ('Rn = R / 2 rifiutato', 'm', "self.Rn <= self.R // 2", "self.Rn < self.R // 2"),
    ('W = 32.768 rifiutato', 'm', "self.W <= 32768", "self.W < 32768"),
    ('F = 8 rifiutato', 'm', "1 <= self.F <= 8", "1 <= self.F < 8"),
    ('2.048 core rifiutati', 'm', "self.NX * self.NY <= 2048", "self.NX * self.NY < 2048"),
    ('Rd fino alla rete rifiutato', 'm', "0 <= k['Rd'] <= self.rete", "0 <= k['Rd'] < self.rete"),
    ('P istruzioni giuste rifiutate', 'm', "len(parole) <= self.P", "len(parole) < self.P"),
    ('uscita doppia scritta due volte rifiutata', 'm', "base not in self.scritti or base not in self.posti_stato,",
     "base not in self.scritti or base not in self.posti_stato and not self.doppio(*arr),"),
    ('uscita scritta due volte da un SEND rifiutata', 'm', "base not in self.scritti or base not in self.posti_stato,",
     "base not in self.scritti or base not in self.posti_stato and nome != 'SEND',"),
    ('parole della fermata vecchie tenute dopo una fermata', 'm', "        self.parole = {}  ",
     "        self.parole = self.parole if getattr(self, 'parola', None) else {}  "),
    ('Rnd = Rn rifiutato', 'm', "0 <= self.Rnd <= self.Rn,", "0 <= self.Rnd < self.Rn,"),
    ('Cp = 2.048 rifiutato', 'm', "0 <= self.Cp <= 2048,", "0 <= self.Cp < 2048,"),
    ('maschera 0xFFFF rifiutata', 'm', "0 <= maschera <= M16,", "0 <= maschera < M16,"),
    ('pezzo che arriva all\'ultimo bit rifiutato', 'm', "<= self.registri[x['registro']]['w'] - x['w'],",
     "< self.registri[x['registro']]['w'] - x['w'],"),
    ('due memorie attaccate rifiutate', 'm', "or x['fine'] <= z['base']\n", "or x['fine'] < z['base']\n"),
    ('costante scritta da una LUT', 'm', "esige(arr not in self.costanti, f", "esige(nome == 'LUT' or arr not in self.costanti, f"),
    ('confrontata solo la prima copia', 'm', "for copia in x['copie']:                                # ISA v2",
     "for copia in x['copie'][:1]:                            # ISA v2"),
    ('LUT nominata come nello stadio 0', 'gg', "st = q.s // II", "st = 0 if q.nome == 'LUT' else q.s // II",
     "st, v = x.s // II, dict(x.v)", "st, v = 0 if x.nome == 'LUT' else x.s // II, dict(x.v)"),
    ('regola §2.5 tolta: stato singolo scritto nello stadio 0', 'mg', "esige(ultimo, f'{dove}: scrive il posto singolo",
     "esige(True, f'{dove}: scrive il posto singolo", "        w.ultimo = not d\n", "        w.ultimo = False\n"),
    ('regola §2.5 tolta: LST nello stadio 0', 'g', "            w.ultimo = True\n", "            w.ultimo = False\n"),
    ('compilatore: vite oltre II in registri singoli', 'gg', "doppio = fine - s > self.II", "doppio = False",
     "        if fine - s > giro:\n            raise NonSta('vita più lunga di due Vcycle')\n", ""),
    ('compilatore: scadenza un ciclo dopo', 'g', "sc = min(b for _a, b in voci)", "sc = min(b for _a, b in voci) + 1"),
]


def rompi(testo, prima, dopo, tutti):
    if testo.count(prima) != 1 and not (tutti and prima in testo):
        raise SystemExit(f'guasto scritto male, {testo.count(prima)} posti: {prima!r}')
    return testo.replace(prima, dopo)


def sorgenti(g):
    testi = {'m': MODELLO, 'g': GENERA}
    for q, dove in enumerate(g[1]):
        testi[dove.lower()] = rompi(testi[dove.lower()], g[2 + 2 * q], g[3 + 2 * q], dove == 'M')
    return testi['m'], testi['g']


def carica(nome, testo):
    x = types.ModuleType(nome)
    x.__file__ = os.path.join(QUI, nome + '.py')
    sys.modules[nome] = x
    exec(compile(testo, x.__file__, 'exec'), x.__dict__)


def prova(lavoro):
    """(nome, None) se nessuna prova se ne accorge, altrimenti (nome, prova ed errore)."""
    nome, m, c, prog, solo_caso = lavoro
    sys.path.insert(0, QUI)
    carica('modello_v4', m)
    carica('genera_v4', c)
    sys.modules.pop('prove_v4', None)
    import prove_v4

    def tempo(*_a):
        raise TimeoutError('non finisce in tempo')
    signal.signal(signal.SIGALRM, tempo)
    signal.alarm(TEMPO if prog > 45 else TEMPO // 2)                                         # le prove sane finiscono in molto meno
    for f in prove_v4.PROVE[-1:] if solo_caso else prove_v4.PROVE:      # solo_caso: la regola serve davvero?
        try:
            f(prog) if f is prove_v4.prova_caso else f()
        except TimeoutError as e:                               # non è un guasto preso: nessuna prova ha detto di no
            return nome, 'NON FINISCE ' + str(e)
        except Exception as e:                                  # noqa: BLE001  (ogni altro errore è un guasto preso)
            return nome, f'{f.__name__}: {type(e).__name__} {str(e)[:90]}'
    return nome, None


def main():
    a = sys.argv[1:]
    n = int(a[a.index('--processi') + 1]) if '--processi' in a else os.cpu_count()
    parte = a[a.index('--parte') + 1] if '--parte' in a else None
    lavori = [(g[0], *sorgenti(g), 120, 'regola §2.5 tolta: stato' in g[0]) for g in GUASTI if parte != 'controlli']
    quanti = len(lavori)
    posti = [x.start() for x in re.finditer(r'(?m)^ +esige\(', MODELLO) if parte != 'regole']
    for p in posti:
        q = MODELLO.index('esige(', p)
        riga = MODELLO.count('\n', 0, q) + 1
        lavori.append((f'controllo tolto, r. {riga}', MODELLO[:q] + '(lambda *_a: None)(' + MODELLO[q + 6:], GENERA, 45, False))
    with multiprocessing.get_context('spawn').Pool(n, maxtasksperchild=1) as pool:
        esiti = list(pool.imap(prova, lavori, chunksize=1))
    esiti = [(nome, None if e and e.startswith('NON FINISCE') else e, e) for nome, e in esiti]
    presi = [x for x in esiti[:quanti] if x[1]]
    for nome, preso, e in esiti[:quanti]:
        print(('PRESO     ' if preso else 'NON PRESO ') + nome + (f'  [{e}]' if e else ''))
    print(f'guasti delle regole: {len(presi)} presi su {quanti}')
    resto = esiti[quanti:]
    print(f'controlli tolti uno alla volta: {sum(bool(x[1]) for x in resto)} visti da una prova su {len(resto)}')
    righe = MODELLO.split('\n')
    for nome, preso, e in resto:
        if not preso:
            k = int(nome.split()[-1])
            print(f'  {"senza, la prova non finisce" if e else "non visto"}, r. {k}: {righe[k - 1].strip()[:110]}')
    sys.exit(len(presi) != quanti)


if __name__ == '__main__':
    main()
