// Quanto dura lo scambio, con le latenze e le bande MISURATE nella 3a su una FPGA (k = 1, extra = 0), o con quelle STIMATE per 8 FPGA
// insieme e l'altro socket (k = 1,5, extra = 101 cicli = 404 ns, conto/otto.py). Una scrittura si vede dopo 55 cicli: scrittura e rilettura
// 343 cicli meno la lettura di una riga 288 (corsa-21-12.txt).  banco durata <k> <extra> <file con 8 x 8 parole da 16 bit> <giri>
static Conf conf_durata(int n, double k, int extra) {
  Conf c; c.n = n; c.a = 11; c.buchi = 0; c.attesa_credito = 0; c.stessa = 0; c.canali = 1; c.lotti = 0;
  c.t.misurati = true; c.t.k = k; c.t.extra = extra; c.t.v0 = c.t.v1 = (uint32_t)(55 * k) + extra; c.t.lw0 = c.t.lw1 = (uint32_t)(52 * k) + extra;
  c.t.pronto = 8; c.t.mescola = false; c.t.banda_r = 0.79 / k; c.t.banda_w = 0.894 / k;
  return c;
}
struct Giro { double tutto, da_ultima, prima; bool bene; std::string perche; };
// un canale per ogni {da, a, righe}, con `copie` lotti; poi si accende
static void solo_questi(Corsa &k, const std::vector<std::array<int, 3>> &lotti, int copie) {
  k.spegni(); k.nuovi_canali(); k.can.clear();
  for (int i = 0; i < 9; i++) { k.arrivo[i].clear(); k.parte[i].clear(); }
  for (auto &l : lotti) {
    uint16_t num = (uint16_t)k.can.size();
    k.arrivo[l[1]][num] = k.parte[l[0]][num] = (int)num; k.can.push_back({l[0], l[1], num, num, std::min(copie, 4), std::min(copie, 4), copie, l[2]});
  }
  k.accendi();
}
static Giro un_giro(const Conf &c, uint64_t seme, const std::vector<std::array<int, 3>> &lotti, int copie = 1) {
  Corsa k(c, seme); solo_questi(k, lotti, copie);
  for (uint64_t i = 0, z = 1000 + k.caso(200); i < z; i++) k.passo();       // sguardi già in fila, in una fase a caso
  k.traffico = true; k.gira(); k.controlla_fine();
  return {(double)(k.ultima_rx - k.prima_tx), (double)(k.ultima_rx - k.ultima_tx), (double)(int64_t)(k.prima_rx - k.ultima_tx), !k.rotta(), k.perche()};
}
static int durata(double k, int extra, const char *file, int giri) {
  int male = 0;
  auto riga = [&](const char *che, int n, const std::vector<std::array<int, 3>> &l, int copie, double righe_per_fpga) {
    double a0 = 1e9, a1 = 0, as = 0, u0 = 1e9, u1 = 0, p0 = 1e9, p1 = 0;
    for (int s = 1; s <= giri; s++) {
      Giro g = un_giro(conf_durata(n, k, extra), s, l, copie);
      if (!g.bene) { male++; printf("MALE %s: %s\n", che, g.perche.c_str()); }
      a0 = std::min(a0, g.tutto); a1 = std::max(a1, g.tutto); as += g.tutto; u0 = std::min(u0, g.da_ultima); u1 = std::max(u1, g.da_ultima);
      p0 = std::min(p0, g.prima); p1 = std::max(p1, g.prima);
    }
    printf("%-34s tutto %5.0f-%5.0f (media %5.0f)", che, a0, a1, as / giri);
    if (righe_per_fpga == 0) printf("  dall'ultima riga uscita: prima entrata %5.0f-%5.0f, ultima %5.0f-%5.0f", p0, p1, u0, u1);
    if (righe_per_fpga > 0) printf("  righe per ciclo e per FPGA %.3f", righe_per_fpga / (as / giri));
    printf("\n"); fflush(stdout);
  };
  printf("k %.2f, extra %d cicli, %d giri\n", k, extra, giri);
  for (int n : {1, 8, 20, 64, 255}) riga(("un lotto da " + std::to_string(n) + " righe").c_str(), 2, {{0, 1, n}}, 1, 0);
  FILE *f = fopen(file, "r"); if (!f) return 2;
  std::vector<std::array<int, 3>> l; int w;
  for (int s = 0; s < 8; s++) for (int d = 0; d < 8; d++) { if (fscanf(f, "%d", &w) != 1) return 2; if (w) l.push_back({s, d, (w + 31) / 32}); }
  fclose(f);
  riga("8 FPGA, un ciclo del programma", 8, l, 1, 0);
  std::vector<std::array<int, 3>> t; for (int s = 0; s < 8; s++) for (int d = 0; d < 8; d++) for (int j = 0; j < 4 && s != d; j++) t.push_back({s, d, 20});    // 4 lotti per coppia, 4 copie: i crediti non limitano
  if (giri > 3) giri = 3;
  riga("banda: 8 FPGA, 7 x 80 lotti da 20", 8, t, 20, 7 * 80 * 20);
  return male != 0;
}
