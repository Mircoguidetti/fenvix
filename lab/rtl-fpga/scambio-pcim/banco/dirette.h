// Prove dirette: una per numero. Ognuna mette lo scambio in un caso preciso e scrive che cosa si aspetta.
struct Diretta : Corsa {
  static Conf base(int n) {
    Conf c; c.n = n; c.a = 9; c.canali = 1; c.lotti = 20; c.righe = 20; c.t.lr0 = 100; c.t.lr1 = 300; c.t.v1 = 50; c.t.pronto = 8;
    return c;
  }
  Diretta(const Conf &c, uint64_t seme) : Corsa(c, seme) { spegni(); nuovi_canali(); accendi(); }
  uint32_t errori(int f) { return reg(f, FNXS_R_ERRORI, false, 0); }
  void vuole(bool v, const char *s) { if (!v) male(s); }
  void passi(int n) { for (int i = 0; i < n && !rotta(); i++) { passo(); host(); } }
  void corri() { traffico = true; gira(); }
  void manda_crude(int f) { for (int i = 0; i < 20000 && !(crude[f].empty() && crudi_cr[f].empty()); i++) { passo(); host(); } vuole(crude[f].empty() && crudi_cr[f].empty(), "le righe date a mano non entrano"); }
  // dopo un errore: regola 9, con rst e caricamento
  void ricomincia() { traffico = false; spegni(); nuovi_canali(); accendi(); corri(); controlla_fine(); }
  uint64_t *campanello(int scrive, int legge) { return (uint64_t *)(void *)(h.vir[legge] + fnxs_off_camp(h.a) + 8 * fnxs_posto(scrive, legge)); }
};

static Esito diretta(int num) {
  Conf c = Diretta::base(num == 1 || num == 5 ? 1 : 3);
  if (num == 7) c.t.v1 = 0;
  std::unique_ptr<Diretta> p(new Diretta(c, 1000 + num)); Diretta &k = *p;
  auto cruda = [&](int f, int a, int lotto, int riga, bool ultima, int kk = 5) { k.crude[f].push_back({a, lotto, 7, kk, riga, ultima}); };
  switch (num) {
    case 1: {                              // registri: valori riletti, scritture vietate da acceso, accensione prima di `fermo`
      k.vuole(k.reg(0, 0, false, 0) == FNXS_IDENTITA && k.reg(0, 1, false, 0) == 1, "identità o versione");
      k.vuole(k.reg(0, 2, false, 0) == 1 && k.reg(0, 6, false, 0) == k.h.sessione, "acceso o sessione");
      k.vuole(k.reg(0, 32 + 64, false, 0) == (uint32_t)k.h.fis[H] && k.reg(0, 32 + 65, false, 0) == (uint32_t)(k.h.fis[H] >> 32), "indirizzo riletto");
      for (int r : {0, 1, 3, 5, 6, 8, 9, 16, 32, 96, 102}) {
        uint32_t prima = k.reg(0, r, false, 0);
        k.reg(0, r, true, ~prima);
        k.vuole(k.errori(0) == 1, "scritto da acceso: manca l'errore 0"); k.vuole(k.reg(0, r, false, 0) == prima || r == 3 || r == 16, "scritto da acceso: è cambiato");
        k.reg(0, 4, true, 1); k.vuole(k.errori(0) == 0, "il bit 0 non si spegne");
      }
      k.reg(0, 7, true, 100 | 30 << 16); k.vuole(k.errori(0) == 0 && k.reg(0, 7, false, 0) == (100 | 30 << 16), "il registro 7 si scrive anche da acceso");
      k.traffico = true; k.gira(2000);
      k.reg(0, 2, true, 0); k.vuole(!(k.reg(0, 3, false, 0) & 2), "banco: serve qualcosa in volo");
      k.reg(0, 2, true, 1); k.vuole(k.errori(0) & 1, "acceso prima di fermo: manca l'errore 0");
      k.vuole(k.reg(0, 2, false, 0) == 0, "acceso prima di fermo");
      k.ricomincia();
      break;
    }
    case 2:                                // una scrittura persa: errore 1, poi 6 perché chi legge rilegge per sempre; la regola 9 rimette a posto
      k.traffico = true; k.gira(3000); k.mem.p[0].guasta_w = 0;
      for (int i = 0; i < 3000; i++) { k.passo(); k.host(); }
      k.vuole(k.errori(0) & 2, "BRESP: manca l'errore 1");
      k.ricomincia();
      break;
    case 3:                                // una lettura andata male: errore 2, si rilegge e arriva tutto
      k.traffico = true; k.gira(2000); k.mem.p[1].guasta_r = 3; k.gira();
      k.vuole(k.errori(1) == 4, "RRESP: manca l'errore 2, o ce ne sono altri");
      k.ricomincia();
      break;
    case 4:                                // righe e crediti per chi non c'è: errore 3, buttati, il resto va avanti
      for (int a : {5, 9, 200}) {
        cruda(0, a, 1, 0, false); cruda(0, a, 1, 1, true); k.manda_crude(0); k.passi(20);
        k.vuole(k.errori(0) == 8, "riga per chi non c'è: manca l'errore 3"); k.reg(0, 4, true, 8);
        k.crudi_cr[0].push_back({a, 3}); k.manda_crude(0); k.passi(20);
        k.vuole(k.errori(0) == 8, "credito per chi non c'è: manca l'errore 3"); k.reg(0, 4, true, 8);
      }
      k.corri(); k.controlla_fine();
      break;
    case 5: case 6: {                      // lotti usciti male: errore 4, si buttano interi, quelli dopo arrivano
      int a = num == 5 ? 255 : 1;
      auto uno = [&](const char *s) { k.manda_crude(0); k.passi(30); k.vuole(k.errori(0) == 16, s); k.reg(0, 4, true, 16); };
      cruda(0, a, 1, 0, false); cruda(0, a, 1, 2, true); uno("riga saltata");
      cruda(0, a, 1, 0, false); cruda(0, a, 1, 2, false); cruda(0, a, 1, 3, false); cruda(0, a, 1, 4, true); uno("riga saltata, e poi quelle giuste");
      cruda(0, a, 1, 1, false); cruda(0, a, 1, 2, true); uno("lotto che non parte da 0");
      cruda(0, a, 1, 0, false); cruda(0, a, 2, 1, false); cruda(0, a, 1, 1, false); cruda(0, a, 2, 2, true); uno("due lotti mescolati");
      cruda(0, a, 1, 0, false); cruda(0, a, 1, 1, true, 6); uno("k cambiato a metà");
      cruda(0, a, 1, 0, false); cruda(0, a, 2, 1, true); uno("numero di lotto cambiato a metà");
      cruda(0, a, 1, 0, false); k.crude[0].push_back({a, 1, 8, 5, 1, true}); uno("corsa cambiata a metà");
      cruda(0, a, 1, 0, false); cruda(0, 255 + 1 - a, 1, 1, true); uno("destinazione cambiata a metà");
      cruda(0, a, 1, 0, false); cruda(0, 0, 1, 1, true); uno("finisce in un lotto per sé stessa");
      for (int i = 0; i < 256; i++) cruda(0, a, 1, i, i == 255);
      uno("lotto da 256 righe");
      k.corri(); k.controlla_fine();
      break;
    }
    case 7: {                              // campanelli impossibili: errore 5, ignorati, e il traffico non se ne accorge
      uint64_t s = (uint64_t)k.h.sessione << 48;
      for (int i = 0; i < 2; i++) {
        uint64_t v = i ? s | (uint64_t)((POS0 + 3) & 0xFFFFFF) << 24 | POS0 : s | (uint64_t)POS0 << 24 | ((POS0 + 513) & 0xFFFFFF);
        k.mem.campanello_host(1, s | (uint64_t)POS0 << 24);
        *k.campanello(0, 1) = v; k.passi(450);
        k.vuole(k.errori(1) & 32, i ? "letto impossibile: manca l'errore 5" : "coda impossibile: manca l'errore 5");
        *k.campanello(0, 1) = 0; k.passi(450); k.reg(1, 4, true, 32);
      }
      *k.campanello(0, 1) = (uint64_t)(k.h.sessione + 1) << 48 | ((POS0 + 9) & 0xFFFFFF);   // sessione sbagliata: niente
      k.passi(450); k.vuole(k.errori(1) == 0, "un campanello di un'altra sessione conta");
      k.corri(); k.controlla_fine();
      break;
    }
    case 8: {                              // il campanello dice di leggere, ma le righe non ci sono mai: errore 6, dopo 2-3 ms
      *k.campanello(0, 1) = (uint64_t)k.h.sessione << 48 | (uint64_t)POS0 << 24 | ((POS0 + 2) & 0xFFFFFF);
      uint64_t t0 = k.mem.ciclo; uint32_t e = 0;
      while (!(e & 64) && k.mem.ciclo - t0 < 900000) { for (int i = 0; i < 2000; i++) { k.passo(); *k.campanello(0, 1) = (uint64_t)k.h.sessione << 48 | (uint64_t)POS0 << 24 | ((POS0 + 2) & 0xFFFFFF); } e = k.errori(1); }
      uint64_t t = k.mem.ciclo - t0;
      k.vuole(e == 64 && t > 2 << 18 && t < (3 << 18) + 5000, "errore 6: manca, o non fra 2 e 3 volte 2^18 cicli");
      k.ricomincia();
      break;
    }
    case 9: case 10: {                     // l'ultimo campanello si perde (o lo copre uno vecchio), poi silenzio: la ripetizione rimette a posto
      int d = num == 9 ? 1 : H;
      for (auto &z : k.can) z.rimasti = z.s == 0 && z.d == d;
      k.traffico = true;
      uint64_t t0 = k.mem.ciclo; bool tolto = false;
      while (!k.finito() && k.mem.ciclo - t0 < 20000 && !k.rotta()) {
        k.passo(); k.host();
        uint64_t camp = k.h.fis[d] + fnxs_off_camp(k.h.a);
        if (!tolto) for (auto i = k.mem.in_arrivo.begin(); i != k.mem.in_arrivo.end(); ++i) if (i->second.ind == camp && k.mem.an[0][d].scritte) { k.mem.in_arrivo.erase(i); tolto = true; break; }
      }
      k.vuole(tolto, "banco: il campanello non si è visto"); k.vuole(k.finito(), "il campanello perso non si ripete");
      break;
    }
    case 11: case 12: {                    // una risposta vecchia arriva dopo righe nuove sullo stesso posto del buffer
      // FPGA 1 riceve dalla 0: il primo messaggio non si vede subito, quindi fallisce; la seconda lettura del tratto ci mette 3.000 cicli.
      for (auto &z : k.can) z.rimasti = z.s == 0 && z.d == 1 ? 40 : 0;
      for (auto &z : k.can) z.cred = z.q = 4;
      k.c.attesa_credito = 0; k.c.buchi = 0; k.c.righe = num == 11 ? 255 : 60; k.c.rx_ferma = 60; k.c.rx_lunga = 60; k.mem.t.lr0 = k.mem.t.lr1 = 20; k.mem.t.v1 = 0;
      k.mem.lenta = 1; k.mem.rovina = 1;
      k.rilegge_ok = true; k.corri(); k.controlla_fine();
      k.vuole(k.mem.lenta == 0 && k.mem.rovina == 0 && k.riletture > 0, "banco: il caso non si è presentato");
      break;
    }
    case 13: {                             // crediti: 16 insieme, lo stesso numero più volte, soli, e l'attesa del registro 7
      for (int i = 0; i < 100; i++) k.crudi_cr[0].push_back({1, 77});
      Canale z{1, 0, 0, 77, 200, 0, 0, 0}; k.parte[1].clear(); k.can.assign(1, z); k.parte[1][77] = 0; k.arrivo[0].clear();
      k.traffico = false; k.manda_crude(0); k.passi(4000);
      k.vuole(k.can[0].cred == 100, "crediti persi o doppi");
      uint32_t soli = k.reg(0, 18, false, 0); k.vuole(soli >= 7 && soli <= 40, "messaggi di soli crediti: troppi o troppo pochi");
      break;
    }
    case 14: {                             // CRC-32C: il valore noto, con e senza l'istruzione del processore; la tabella dell'RTL la provano tutte le corse
      const char *s = "123456789"; k.vuole(~fnxs_crc(0xFFFFFFFFu, s, 9) == 0xE3069283u, "CRC-32C del valore noto");
      uint8_t b[64]; for (int g = 0; g < 200; g++) {
        for (auto &y : b) y = (uint8_t)k.caso.g();
        uint32_t a = fnxs_crc(0xFFFFFFFFu, b, 64), d = 0xFFFFFFFFu; for (uint8_t y : b) d = fnxs_crc(d, &y, 1);   // a un byte alla volta non usa l'istruzione
        k.vuole(a == d, "CRC: le due strade non danno lo stesso valore");
      }
      break;
    }
    case 15: {                             // latenza: un lotto da 8 righe con i tempi misurati arriva entro 640 cicli (progetto §4: 640-740 STIMATI)
      Giro g = un_giro(conf_durata(2, 1, 0), 5, {{0, 1, 8}});
      k.vuole(g.bene && g.da_ultima < 640, "un lotto da solo ci mette troppo");
      break;
    }
    case 16: {                             // `letto` si ridà ogni quarto di anello anche se non c'è altro da dire (qui i crediti tornano tardissimo)
      std::vector<std::array<int, 3>> l; for (int i = 0; i < 40; i++) l.push_back({1, 0, 20});
      Conf d = conf_durata(8, 1, 0); d.a = 9; d.attesa_min = 60000;
      Giro g = un_giro(d, 5, l, 4);        // 160 lotti, 3.360 righe in un anello da 512: senza, si aspetterebbe la ripetizione (4.096 cicli)
      k.vuole(g.bene, g.perche.c_str()); k.vuole(g.tutto < 14000, ("flusso lento con l'anello piccolo: " + std::to_string(g.tutto)).c_str());
      break;
    }
    case 17:                               // tante righe per sé stessa con la macchina che si ferma: la fila corta non trabocca
      for (auto &z : k.can) { z.rimasti = z.s == 0 && z.d == 0 ? 300 : 0; z.q = z.cred = 64; }
      k.c.rx_ferma = 60; k.c.rx_lunga = 80; k.c.buchi = 0; k.c.attesa_credito = 0;
      k.corri(); k.controlla_fine();
      break;
    case 18:                               // tanti lotti da una riga e chi riceve quasi sempre fermo: la fila dei lotti pronti (64) si riempie prima del buffer
      for (auto &z : k.can) { z.rimasti = z.s == 0 && z.d == 1 ? 900 : 0; z.q = z.cred = 900; }
      k.c.righe = 1; k.c.rx_ferma = 200; k.c.rx_lunga = 300; k.c.buchi = 0; k.c.attesa_credito = 0;
      k.corri(); k.controlla_fine();
      break;
    case 19: {                             // una CL che non risponde: la shell dà 0xFFFFFFFF, che non è né `fermo` né `acceso`
      auto leggi = k.h.p.leggi; auto aspetta = k.h.p.aspetta_us;
      k.h.p.leggi = [](void *t, int f, unsigned r) { return f == 1 && r == FNXS_R_STATO ? 0xFFFFFFFFu : ((Corsa *)t)->reg(f, r, false, 0); };
      k.h.p.aspetta_us = [](void *, unsigned) {};
      k.vuole(fnxs_spegni(&k.h) == -1, "una FPGA che non risponde passa per ferma");
      k.vuole(fnxs_accendi(&k.h) == -1, "una FPGA che non risponde passa per accesa");
      k.h.p.leggi = leggi; k.vuole(fnxs_spegni(&k.h) == 0, "non si ferma");
      k.h.p.leggi = [](void *t, int f, unsigned r) { uint32_t v = ((Corsa *)t)->reg(f, r, false, 0); return f == 1 && r == FNXS_R_ID ? v + 1 : v; };
      k.vuole(fnxs_accendi(&k.h) == -1 && !(k.reg(0, 2, false, 0) & 1), "si accende con un'altra identità");
      k.h.p.leggi = [](void *t, int f, unsigned r) { uint32_t v = ((Corsa *)t)->reg(f, r, false, 0); return f == 1 && r == FNXS_R_VERSIONE ? v + 1 : v; };
      k.vuole(fnxs_accendi(&k.h) == -1 && !(k.reg(0, 2, false, 0) & 1), "si accende con un'altra versione");
      k.h.p.leggi = leggi; k.h.p.aspetta_us = aspetta;
      auto scrivi = k.h.p.scrivi;          // una che non sente il comando resta ferma: non sono tutte accese
      k.h.p.scrivi = [](void *t, int f, unsigned r, uint32_t v) { if (f != 1 || r != FNXS_R_COMANDO) ((Corsa *)t)->reg(f, r, true, v); };
      k.mem.disponi(3, k.h.a, POS0, k.h.fis); k.mem.acceso = true;
      k.vuole(fnxs_accendi(&k.h) == -1 && (k.reg(0, 2, false, 0) & 1), "una FPGA che non si accende passa per accesa");
      k.h.p.scrivi = scrivi;
      k.ricomincia();
      break;
    }
    case 20:                               // spenta con un indirizzo che la shell non ha ancora preso e nient'altro in volo: non è ferma
      k.mem.aw_chiuso = true; k.traffico = true; k.passi(1000); k.traffico = false;
      k.reg(0, 2, true, 0); k.passi(3000);
      k.vuole(!(k.reg(0, 3, false, 0) & 2), "ferma con un indirizzo di scrittura in attesa");
      k.mem.aw_chiuso = false; k.passi(1000); k.vuole(k.reg(0, 3, false, 0) == 2, "non si ferma");
      k.ricomincia();
      break;
    case 21:                               // la sessione sale a ogni accensione, la stessa in tutte: più uno della più alta, e dopo 0xFFFF torna a 1
      for (int g = 0; g < 3; g++) {
        uint32_t prima = k.h.sessione; k.spegni(); k.nuovi_canali();
        if (g == 1) { k.reg(1, 6, true, 700); prima = 700; }
        if (g == 2) { k.reg(2, 6, true, 0xFFFF); prima = 0; }
        k.accendi();
        for (int f = 0; f < 3; f++) k.vuole(k.reg(f, 6, false, 0) == prima + 1 && k.h.sessione == prima + 1, "sessione");
      }
      k.corri(); k.controlla_fine();
      break;
    case 22: {                             // registro 7: ogni quanto uno sguardo, quanto aspetta un credito
      Canale z{1, 0, 0, 77, 200, 0, 0, 0}; k.parte[1].clear(); k.can.assign(1, z); k.parte[1][77] = 0;
      for (int att : {0, 300, 5000}) {
        k.reg(0, 7, true, 48 | (uint32_t)att << 16); uint32_t p = k.reg(0, 18, false, 0); uint64_t t0 = k.mem.ciclo;
        k.crudi_cr[0].push_back({1, 77}); while (k.reg(0, 18, false, 0) == p && k.mem.ciclo - t0 < 9000) {}
        int t = (int)(k.mem.ciclo - t0) - att; k.vuole(t >= 0 && t < 40, "attesa di un credito"); k.passi(3000);
      }
      for (int cad : {48, 200, 1000}) {
        k.reg(0, 7, true, cad | 64 << 16); k.passi(1500); uint64_t p = k.mem.p[0].sguardi; k.passi(cad * 20); int s = (int)(k.mem.p[0].sguardi - p);
        k.vuole(s >= 19 && s <= 21, "cadenza degli sguardi");
      }
      break;
    }
    case 23: {                             // messaggi con il CRC giusto e un campo sbagliato, e campanelli dell'altra sessione o impossibili: né la FPGA né l'host li prendono
      auto testata = [&](uint8_t *t, int da, int male) {         // `male`: 1 segno, 2 sessione, 3 mittente, 4 crediti, 5 righe oltre la coda, 0 giusta
        memset(t, 0, 128); uint32_t w0 = (male == 1 ? 0x5847u : FNXS_SEGNO) | (uint32_t)(k.h.sessione + (male == 2)) << 16, w1 = POS0 | (uint32_t)(da + (male == 3)) << 24;
        memcpy(t, &w0, 4); memcpy(t + 4, &w1, 4); t[16] = male == 5; t[17] = male == 4 ? 17 : 0;
        uint32_t s = 0xFFFFFFFFu; if (male == 5) s = fnxs_crc(s, t + 64, 64); s = ~fnxs_crc(s, t, 64); memcpy(t + 20, &s, 4);
      };
      uint64_t s = (uint64_t)k.h.sessione << 48, uno = s | (uint64_t)POS0 << 24 | ((POS0 + 1) & 0xFFFFFF);
      fnxs_lotto l; uint8_t *an = k.h.vir[H]; uint64_t *cam = k.campanello(0, H);
      for (uint64_t v : std::initializer_list<uint64_t>{uno + (1ull << 48), uno + 512, s | (uint64_t)((POS0 + 3) & 0xFFFFFF) << 24 | POS0}) {
        testata(an, 0, 0); *cam = v; k.vuole(!fnxs_ricevi(&k.h, 0, &l) && !k.h.messaggi && k.h.f[0].scritta == POS0 && k.h.f[0].letto_da == POS0, "l'host crede a un campanello sbagliato");
        k.vuole(k.h.errore == (v >> 48 == k.h.sessione), "errore dell'host per un campanello impossibile"); k.h.errore = 0;
      }
      for (int m : {1, 2, 3, 4, 5, 0}) {
        testata(an, 0, m); *cam = uno; int r = fnxs_ricevi(&k.h, 0, &l);
        k.vuole(r == 0 && k.h.messaggi == (m == 0), m ? "l'host prende un messaggio sbagliato" : "banco: il messaggio giusto non passa");
      }
      an = k.h.vir[1]; cam = k.campanello(0, 1);
      for (int m : {1, 2, 3, 4, 0}) {
        testata(an, 0, m); for (int i = 0; i < 2000; i++) { *cam = uno; k.passo(); }
        k.vuole(k.reg(1, 20, false, 0) == (m == 0), m ? "la FPGA prende un messaggio sbagliato" : "banco: il messaggio giusto non passa");
      }
      k.vuole(k.reg(1, 22, false, 0) > 4, "banco: nessuna rilettura");
      k.ricomincia();
      break;
    }
    case 24: {                             // una rilettura, poi tutto arriva e silenzio per più di 3 x 2^18 cicli: niente errore 6. Intanto un campanello ogni 512 cicli
      for (auto &z : k.can) z.rimasti = z.s == 0 && z.d == 1 ? 20 : 0;
      k.mem.rovina = 1; k.rilegge_ok = true; k.corri(); k.passi(20000);
      uint32_t p = k.reg(0, 19, false, 0); uint64_t t0 = k.mem.ciclo; k.passi(850000);
      int d = (int)(k.reg(0, 19, false, 0) - p) - (int)((k.mem.ciclo - t0) / 512);
      k.vuole(d >= -1 && d <= 1, "un campanello ogni 512 cicli"); k.vuole(k.errori(1) == 0, "errore 6 senza motivo");
      k.controlla_fine(); k.vuole(k.riletture > 0, "banco: nessuna rilettura");
      break;
    }
    case 25: {                             // registro 23: un lotto pronto e l'anello pieno, ogni ciclo conta
      for (int j = 0; j < 3; j++) for (int i = 0; i < 200; i++) cruda(0, 255, j, i, i == 199);
      for (int i = 0; i < 3000; i++) k.passo();                  // l'host non legge
      uint32_t p = k.reg(0, 23, false, 0); for (int i = 0; i < 5000; i++) k.passo();
      int d = (int)(k.reg(0, 23, false, 0) - p); k.vuole(d >= 5000 && d <= 5002, ("cicli senza posto: " + std::to_string(d)).c_str());
      k.ricomincia(); k.vuole(k.reg(0, 23, false, 0) < 5000, "banco: registro 23 non azzerato");
      break;
    }
    case 26: {                             // i crediti soli hanno il loro turno anche con il canale sempre pieno di lotti per un altro
      for (int n : {8, 9, 10, 15}) {
        Conf d = Diretta::base(3); d.a = 11; d.attesa_credito = 0; d.buchi = 0; d.t.lr0 = d.t.lr1 = 50; d.t.v1 = 0;
        Corsa z(d, 5); std::vector<std::array<int, 3>> l(24, {0, 1, n}); l.push_back({2, 0, 1}); solo_questi(z, l, 60);
        z.can.back().q = z.can.back().cred = 1; z.traffico = true; z.gira(); z.controlla_fine();
        k.vuole(!z.rotta(), z.perche().c_str()); k.vuole(z.ritardo_credito[2] < 420, ("un credito solo aspetta " + std::to_string(z.ritardo_credito[2]) + " cicli").c_str());
      }
      break;
    }
    case 27:                               // un programma nuovo con meno FPGA di quello di prima: si spengono tutte; senza `tutte` non dice "ferme"
      k.h.n = 2; k.vuole(fnxs_spegni(&k.h) == 0 && k.reg(2, 3, false, 0) == 2, "una FPGA che non si usa resta accesa");
      { auto leggi = k.h.p.leggi; auto aspetta = k.h.p.aspetta_us; k.h.p.aspetta_us = [](void *, unsigned) {};
        k.h.p.leggi = [](void *t, int f, unsigned r) { return f == 2 ? 0xFFFFFFFFu : ((Corsa *)t)->reg(f, r, false, 0); };
        k.vuole(fnxs_spegni(&k.h) == -1, "una FPGA che non si usa e non si ferma passa"); k.h.p.leggi = leggi; k.h.p.aspetta_us = aspetta; }
      k.h.tutte = 0; k.vuole(fnxs_spegni(&k.h) == -1, "`tutte` dimenticato passa");
      k.h.n = k.h.tutte = 3; k.ricomincia();
      break;
    case 28: {                             // l'host: più di 255 righe non partono, e quello dopo sì
      static uint8_t d[256 * 64]; k.vuole(fnxs_manda(&k.h, 1, 1, 1, 1, 256, d) == -1 && k.h.errore == 4 && k.h.f[1].coda == POS0, "l'host manda 256 righe");
      k.h.errore = 0; k.corri(); k.controlla_fine();
      break;
    }
    case 29: {                             // `letto` si ridà ogni quarto di anello, non più tardi
      Conf d = conf_durata(2, 1, 0); d.a = 9; d.attesa_min = 60000; Corsa z(d, 5); solo_questi(z, std::vector<std::array<int, 3>>(20, {0, 1, 20}), 4);
      z.traffico = true; int peggio = 0;
      while (!z.rotta() && z.lotti_ok < 80) { z.passo(); z.host(); peggio = std::max(peggio, (int)(z.lotti_ok * 21 - z.mem.an[0][1].letto)); if (z.mem.ciclo > 200000) z.male("lento"); }
      k.vuole(!z.rotta(), z.perche().c_str()); k.vuole(peggio < 128 + 21 + 40, ("righe lette e non dette: " + std::to_string(peggio)).c_str());
      break;
    }
    case 30: {                             // lo stesso per l'host
      Conf d = conf_durata(1, 1, 0); d.a = 9; d.attesa_min = 60000;
      Corsa z(d, 5); solo_questi(z, std::vector<std::array<int, 3>>(20, {0, H, 20}), 4);
      z.traffico = true; uint64_t t0 = z.mem.ciclo; while (!z.rotta() && z.lotti_ok < 80 && z.mem.ciclo - t0 < 50000) { z.passo(); z.host(); }
      k.vuole(!z.rotta(), z.perche().c_str()); k.vuole(z.mem.ciclo - t0 < 6000, ("verso l'host, flusso lento con l'anello piccolo: " + std::to_string(z.mem.ciclo - t0)).c_str());
      break;
    }
    case 31:                               // `niente` aspetta anche le righe per sé stessa che la macchina non ha ancora preso
      k.mac[0].ferma_fino = ~0ull; for (int i = 0; i < 6; i++) cruda(0, 0, 1, i, i == 5);
      k.manda_crude(0); k.passi(200); k.vuole(k.reg(0, 3, false, 0) == 1, "`niente` con delle righe in fila per sé stessa");
      k.ricomincia();
      break;
    case 32: {                             // conferme lentissime: al più 32 scritture in volo (lo guarda l'arbitro)
      Conf d = Diretta::base(3); d.t.lw0 = d.t.lw1 = 3000; d.attesa_credito = 0;
      Giro g = un_giro(d, 5, std::vector<std::array<int, 3>>(40, {0, 1, 1}), 4); k.vuole(g.bene, g.perche.c_str());
      break;
    }
    case 33: {                             // una shell che prende l'indirizzo solo quando vede il dato,
      Conf d = Diretta::base(3); d.t.aw_aspetta_w = true; d.t.pronto = 4;
      Corsa z(d, 5); z.spegni(); z.nuovi_canali(); z.accendi(); z.traffico = true; z.gira(); z.controlla_fine(); k.vuole(!z.rotta(), z.perche().c_str());
      break;
    }
    case 34: case 36: {                    // un credito per la 1 e uno per la 2, dalla 0, in due casi scomodi
      k.can.clear(); for (int i = 0; i < 9; i++) { k.arrivo[i].clear(); k.parte[i].clear(); }
      k.can.push_back({1, 0, 0, 111, 9, 0, 0, 0}); k.parte[1][111] = 0; k.can.push_back({2, 0, 0, 222, 9, 0, 0, 0}); k.parte[2][222] = 1;
      if (num == 34) {                     // la 0 si spegne con W fermo e i due messaggi in fila: ognuno arriva a chi deve
        k.mem.w_chiuso = true; k.crudi_cr[0].push_back({1, 111}); k.crudi_cr[0].push_back({2, 222}); k.manda_crude(0); k.passi(300);
        k.reg(0, 2, true, 0); k.passi(20); k.mem.w_chiuso = false; k.passi(4000);
        k.vuole(k.reg(0, 3, false, 0) == 2 && k.can[0].cred == 1 && k.can[1].cred == 1, "spenta con dei messaggi in fila");
      } else {                             // la macchina 1 non prende righe, l'anello da 0 a 1 è pieno: il credito per la 2 parte lo stesso, quello per la 1 no
        k.mac[1].ferma_fino = ~0ull; for (int j = 0; j < 14; j++) for (int i = 0; i < 127; i++) cruda(0, 1, j, i, i == 126);
        for (int i = 0; i < 6000; i++) k.passo();
        k.crude[0].clear(); k.crudi_cr[0].push_back({1, 111}); k.crudi_cr[0].push_back({2, 222}); for (int i = 0; i < 6000; i++) k.passo();
        k.vuole(k.can[0].cred == 0, "banco: l'anello non è pieno"); k.vuole(k.can[1].cred == 1, "un anello pieno ferma i crediti per gli altri");
      }
      k.ricomincia();
      break;
    }
    case 35:                               // una shell che regge pochissime letture insieme: lento, ma arriva tutto
      for (int n : {1, 3, 6}) for (int cad : {1, 48}) {
        Conf d = conf_durata(2, 1, 0); d.t.letture = n; d.cadenza = cad | 64 << 16;
        Giro g = un_giro(d, 5, {{0, 1, 20}, {1, 0, 20}, {0, H, 5}}, 10); k.vuole(g.bene, g.perche.c_str());
      }
      break;
    case 37:                               // `niente` a metà di un lotto non è vero, neanche se la macchina si ferma lì
      k.passi(1000); cruda(0, 1, 1, 0, false); k.manda_crude(0); k.passi(500); k.vuole(k.reg(0, 3, false, 0) == 1, "`niente` a metà di un lotto");
      k.ricomincia();
      break;
    case 38: {                             // più di 1.024 crediti per verso: le code dell'host fanno il giro
      Conf d = Diretta::base(1); d.canali = 4; d.lotti = 1; d.righe = 2; d.q = 4; d.stessa = 0; d.attesa_credito = 20; Corsa z(d, 5); z.spegni(); z.nuovi_canali();
      for (auto &y : z.can) y.rimasti = 2500;
      z.accendi(); z.traffico = true; z.gira(); z.controlla_fine(); k.vuole(!z.rotta(), z.perche().c_str());
      break;
    }
    case 39: {                             // l'host non accende se una FPGA non è ferma o se i suoi numeri sono sbagliati, e non tocca niente
      k.traffico = true; k.gira(2000); uint16_t s = k.h.sessione;
      k.vuole(fnxs_accendi(&k.h) == -1 && k.h.sessione == s && k.errori(0) == 0, "si riaccende senza spegnere");
      k.corri(); k.controlla_fine(); k.traffico = false; k.spegni();
      for (int a : {8, 16}) { k.h.a = a; k.vuole(fnxs_accendi(&k.h) == -1, "`a` sbagliato passa"); }
      k.h.a = 9;
      for (int n : {0, 4, 9}) { k.h.n = n; k.vuole(fnxs_accendi(&k.h) == -1, "`n` sbagliato passa"); }
      k.h.n = 3; k.mem.acceso = true; k.reg(2, 2, true, 1); k.h.n = 2; k.vuole(fnxs_accendi(&k.h) == -1, "si accende con una FPGA della macchina ancora accesa");
      k.h.n = 3; k.vuole(k.h.sessione == s, "ha toccato qualcosa"); k.ricomincia();
      break;
    }
    case 40:                               // un programma nuovo con meno FPGA: a quelle di prima nessuno scrive più
      k.traffico = true; k.gira(2000); k.traffico = false; k.spegni(); k.h.n = k.c.n = 2; k.nuovi_canali(); k.accendi(); k.corri(); k.controlla_fine();
      break;
    case 41: {                             // le due code dell'host piene (1.024 crediti): errore bit 1, niente si perde
      for (int i = 0; i < FNXS_CODA_CREDITI; i++) k.vuole(fnxs_rendi(&k.h, 0, (uint16_t)i) == 1, "la coda da rendere si riempie prima");
      k.vuole(!k.h.errore && !fnxs_rendi(&k.h, 0, 9) && k.h.errore == 2, "un credito di troppo da rendere passa");
      k.h.f[0].rr = k.h.f[0].rw; k.h.errore = 0;
      for (int i = 0; i < 1100; i++) k.crudi_cr[0].push_back({255, (uint16_t)i});
      fnxs_lotto l; uint16_t c1; int visti = 0; uint64_t t0 = k.mem.ciclo;
      while (!k.h.errore && k.mem.ciclo - t0 < 40000) { k.passo(); fnxs_ricevi(&k.h, 0, &l); }
      k.vuole(k.h.errore == 2 && k.h.f[0].aw - k.h.f[0].ar <= FNXS_CODA_CREDITI && k.h.f[0].aw > FNXS_CODA_CREDITI - 16, "coda dei crediti avuti piena: manca l'errore");
      k.h.errore = 0;
      while (visti < 1100 && k.mem.ciclo - t0 < 80000 && !k.rotta()) {
        while (fnxs_credito(&k.h, 0, &c1)) k.vuole(c1 == visti++, "un credito perso o fuori ordine");
        k.passo(); fnxs_ricevi(&k.h, 0, &l);
      }
      k.vuole(visti == 1100, "crediti persi con la coda piena"); k.ricomincia();
      break;
    }
    case 42: {                             // chi legge gira fra i partecipanti: sei mandano di continuo, la 7 un lotto per volta e non aspetta che abbiano finito
      Corsa z(conf_durata(8, 1, 0), 1); std::vector<std::array<int, 3>> l;
      for (int f = 0; f < 6; f++) for (int j = 0; j < 8; j++) l.push_back({f, 6, 20});
      l.push_back({7, 6, 1}); solo_questi(z, l, 60); for (auto &y : z.can) y.q = y.cred = 8;
      z.can.back().q = z.can.back().cred = 1; z.traffico = true; uint64_t u = z.mem.ciclo, peggio = 0, prima = 0; int visti = 0;
      while (!z.rotta() && visti < 6 && peggio < 20000) {
        z.passo(); z.host(); peggio = std::max(peggio, z.mem.ciclo - u);
        if (z.can.back().arrivo != prima) { prima = z.can.back().arrivo; u = z.mem.ciclo; visti++; }
      }
      k.vuole(!z.rotta(), z.perche().c_str()); k.vuole(peggio < 20000, "un mittente aspetta che gli altri abbiano finito");
      break;
    }
    case 43: {                             // SLVERR con dati credibili: si buttano lo stesso. Una testata, una riga, uno sguardo
      int rotte = 0;
      for (int che : {0, 1}) {
        Corsa z(Diretta::base(2), 5); solo_questi(z, {{0, 1, 100}}, 1); uint64_t inizio = z.h.fis[1] + fnxs_off_anello(z.h.a, 0);
        bool fatto = false; z.rilegge_ok = true;
        // il credito torna alla 0 in un messaggio di una riga sola; le righe da 64 in poi arrivano in una lettura senza testata
        z.mem.rompi = [&](int f, int id, uint64_t ind) { bool v = !fatto && id < 24 && (che ? f == 1 && ind >= inizio + 4096 && ind < inizio + 32768 : f == 0); fatto |= v; return v; };
        int f = che; z.traffico = true; z.gira(); uint32_t e = z.reg(f, 4, false, 0), ri = z.reg(f, 22, false, 0); z.reg(f, 4, true, e); z.controlla_fine(); rotte += fatto;
        k.vuole(!z.rotta(), z.perche().c_str()); k.vuole(ri == 1 && e == 4, che ? "una riga con SLVERR passa" : "una testata con SLVERR passa");
      }
      // l'anello da 0 a 1 è pieno e la 1 ferma; uno sguardo con SLVERR dice alla 0 che la 1 ha letto tutto: se ci crede, scrive sopra
      k.mac[1].ferma_fino = ~0ull; for (int j = 0; j < 20; j++) for (int i = 0; i < 127; i++) cruda(0, 1, j, i, i == 126);
      for (int i = 0; i < 8000; i++) k.passo();
      bool fatto = false; k.mem.rompi = [&](int f, int id, uint64_t) { bool v = !fatto && f == 0 && id >= 24; fatto |= v; return v; };
      k.mem.bugia = [&](uint8_t *d) { uint64_t v; memcpy(&v, d + 8, 8); v = (v & ~(0xFFFFFFull << 24)) | ((k.mem.an[0][1].scritte + POS0) & 0xFFFFFF) << 24; memcpy(d + 8, &v, 8); };
      for (int i = 0; i < 4000; i++) k.passo();
      k.vuole(rotte + fatto == 3 && k.errori(0) == 4, "banco: il caso non si è presentato"); k.mem.rompi = nullptr; k.mem.bugia = nullptr;
      k.crude[0].clear(); k.ricomincia();
      break;
    }
    default: k.male("prova che non c'è");
  }
  return {!k.rotta(), k.perche(), k.mem.ciclo, k.lotti_ok, k.crediti_ok, k.riletture};
}
