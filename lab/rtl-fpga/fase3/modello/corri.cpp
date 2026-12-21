// corri: corse lunghe del modello C++ senza Python a ogni ciclo (MODELLO-CPP.md §2 e §3 punto 5).
//
// Uso: corri PROGRAMMA.fnxm INGRESSI N [--stato C1,C2,...]
//   INGRESSI: righe "ciclo nome_hex valore_hex": dal ciclo dato l'ingresso vale quel valore (resta finché non cambia);
//             ogni ingresso deve avere un valore dal ciclo 0.
//   Scrive su stdout, per ogni ciclo, "ciclo sha256" dello stato per nome nella forma fissa di veloce.forma_stato;
//   con --stato, ai cicli dati anche "stato ciclo nome_hex parola0_hex parola1_hex ..." per uscite, registri e memorie.
//   Su un errore del modello scrive "errore Vcycle k: testo" ed esce con 1.
#include "motore.cpp"

#include <algorithm>
#include <chrono>
#include <iostream>

namespace {

// SHA-256 (FIPS 180-4), scritto qui: niente librerie esterne
struct Sha256 {
    uint32_t h[8] = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
    uint8_t blocco[64];
    size_t n = 0;
    uint64_t bit = 0;
    static uint32_t ror(uint32_t x, int r) { return (x >> r) | (x << (32 - r)); }
    void comprimi() {
        static const uint32_t K[64] = {
            0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
            0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
            0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
            0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
            0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
            0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
            0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
            0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2};
        uint32_t w[64];
        for (int i = 0; i < 16; i++)
            w[i] = (uint32_t)blocco[4 * i] << 24 | (uint32_t)blocco[4 * i + 1] << 16 | (uint32_t)blocco[4 * i + 2] << 8 |
                   blocco[4 * i + 3];
        for (int i = 16; i < 64; i++) {
            uint32_t s0 = ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3);
            uint32_t s1 = ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16] + s0 + w[i - 7] + s1;
        }
        uint32_t a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
        for (int i = 0; i < 64; i++) {
            uint32_t t1 = hh + (ror(e, 6) ^ ror(e, 11) ^ ror(e, 25)) + ((e & f) ^ (~e & g)) + K[i] + w[i];
            uint32_t t2 = (ror(a, 2) ^ ror(a, 13) ^ ror(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
            hh = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
        }
        h[0] += a; h[1] += b; h[2] += c; h[3] += d; h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
    }
    void agg(const void *dati, size_t len) {
        const uint8_t *p = (const uint8_t *)dati;
        bit += 8ull * len;
        while (len) {                              // a blocchi interi di 64 byte, non un byte alla volta
            size_t q = std::min(len, (size_t)64 - n);
            memcpy(blocco + n, p, q);
            n += q; p += q; len -= q;
            if (n == 64) { comprimi(); n = 0; }
        }
    }
    std::string fine() {
        uint64_t b = bit;                          // la lunghezza è quella prima del riempimento
        uint8_t uno = 0x80, zero = 0;
        agg(&uno, 1);
        while (n != 56) agg(&zero, 1);
        uint8_t lun[8];
        for (int i = 0; i < 8; i++) lun[i] = (uint8_t)(b >> (56 - 8 * i));
        agg(lun, 8);
        char out[65];
        for (int i = 0; i < 8; i++) snprintf(out + 8 * i, 9, "%08x", h[i]);
        return std::string(out, 64);
    }
};

struct Voce {                       // un nome dello stato: dove sono le sue parole nel buffer di Macchina::stato
    std::string nome;
    size_t inizio, n;
};

}  // namespace

// un messaggio d'errore su stdout con la sua lunghezza: un nome può contenere NUL (revisione T4 giro 2)
static void di(const std::string &testo) {
    fwrite(testo.data(), 1, testo.size(), stdout);
    fputc('\n', stdout);
}

int main(int argc, char **argv) {
    if (argc < 4) {
        fprintf(stderr, "uso: corri PROGRAMMA.fnxm INGRESSI N [--stato C1,C2,...]\n");
        return 2;
    }
    std::ifstream f(argv[1]);
    std::stringstream ss;
    ss << f.rdbuf();
    std::set<long> fotografie;
    bool senza_hash = false;                      // solo per misurare la velocità del motore da solo
    for (int i = 4; i < argc; i++) if (std::string(argv[i]) == "--senza-hash") senza_hash = true;
    for (int i = 4; i + 1 < argc; i++)
        if (std::string(argv[i]) == "--stato") {
            std::stringstream l(argv[i + 1]);
            std::string x;
            while (std::getline(l, x, ',')) fotografie.insert(atol(x.c_str()));
        }
    Macchina *m;
    try {
        m = new Macchina(leggi(ss.str()));
    } catch (Errore &e) {
        di("errore caricamento: " + e.testo);
        return 1;
    } catch (std::exception &e) {
        di(std::string("errore caricamento: file .fnxm malformato: ") + e.what());
        return 1;
    }
    Programma &p = m->p;
    // ingressi: per nome, i cambi per ciclo
    std::map<std::string, int> ix;
    for (size_t i = 0; i < p.ingressi.size(); i++) ix[p.ingressi[i].nome] = (int)i;
    std::map<long, std::vector<std::pair<int, std::vector<uint16_t>>>> cambi;
    {
        std::ifstream g(argv[2]);
        std::string riga;
        while (std::getline(g, riga)) {                  // una riga: ciclo nome_hex valore_hex, niente altro
            std::istringstream l(riga);
            long ciclo;
            std::string nome, val, resto;
            if (riga.find_first_not_of(" \t\r") == std::string::npos) continue;
            if (!(l >> ciclo >> nome >> val) || (l >> resto) || ciclo < 0) {
                di("errore: riga degli ingressi illeggibile: " + riga);
                return 1;
            }
            std::string n = da_hex(nome);
            if (!ix.count(n)) { di("errore: ingresso sconosciuto " + n); return 1; }
            const Ingresso &in = p.ingressi[ix[n]];
            // come modello_rif.scrivi_ingressi: solo cifre esadecimali, valore che sta in w bit
            size_t z = val.find_first_not_of('0');
            std::string cifre = z == std::string::npos ? "0" : val.substr(z);
            if (val.empty() || val.find_first_not_of("0123456789abcdefABCDEF") != std::string::npos) {
                di("errore: ingresso " + n + " al ciclo " + std::to_string(ciclo) + ": valore non esadecimale " + val);
                return 1;
            }
            int d0 = (int)strtoul(cifre.substr(0, 1).c_str(), nullptr, 16), bit0 = 0;
            while (d0 >> bit0) bit0++;
            long bit = 4 * ((long)cifre.size() - 1) + bit0;
            if (bit > in.w) {
                di("errore: ingresso " + n + " = 0x" + cifre + " al ciclo " + std::to_string(ciclo) + " non sta in " + std::to_string(in.w) + " bit");
                return 1;
            }
            val = cifre;
            std::vector<uint16_t> parole(in.parole.size(), 0);
            for (size_t i = 0; i < parole.size(); i++) {      // valore esadecimale, parole a 16 bit dal fondo
                long fine = (long)val.size() - 4 * (long)i;
                if (fine <= 0) break;
                long ini = std::max(0L, fine - 4);
                parole[i] = (uint16_t)strtoul(val.substr(ini, fine - ini).c_str(), nullptr, 16);
            }
            cambi[ciclo].push_back({ix[n], parole});
        }
        if (!g.eof()) { printf("errore: file degli ingressi illeggibile\n"); return 1; }
    }
    {   // come veloce.forma_stato: la forma per nome non distingue un registro da una memoria con lo stesso nome
        std::set<std::string> registri;
        for (auto &x : p.registri) registri.insert(x.nome);
        for (auto &mm : p.memorie)
            if (registri.count(mm.nome)) {
                di("errore: forma dello stato: nome usato sia da un registro sia da una memoria: " + mm.nome);
                return 1;
            }
    }
    // voci dello stato nella forma fissa: 'U' uscite per nome, 'S' registri e memorie per nome
    std::vector<Voce> uscite, resto;
    size_t pos = 0;
    for (auto &x : p.registri) { resto.push_back({x.nome, pos, x.parole.size()}); pos += x.parole.size(); }
    for (auto &x : p.uscite) { uscite.push_back({x.nome, pos, x.parole.size()}); pos += x.parole.size(); }
    for (auto &mm : p.memorie) { resto.push_back({mm.nome, pos, (size_t)mm.prof * mm.ppv}); pos += (size_t)mm.prof * mm.ppv; }
    auto per_nome = [](const Voce &a, const Voce &b) { return a.nome < b.nome; };
    std::sort(uscite.begin(), uscite.end(), per_nome);
    std::sort(resto.begin(), resto.end(), per_nome);
    std::vector<uint16_t> buf(m->parole_stato() + 1);
    std::vector<std::vector<uint16_t>> valore(p.ingressi.size());
    char *fine_n = nullptr;
    long N = std::strtol(argv[3], &fine_n, 10);
    if (*argv[3] == 0 || *fine_n != 0 || N < 0) { di(std::string("errore: numero di Vcycle non valido: ") + argv[3]); return 2; }
    auto t0 = std::chrono::steady_clock::now();
    for (long ciclo = 0; ciclo < N; ciclo++) {
        auto it = cambi.find(ciclo);
        if (it != cambi.end())
            for (auto &cv : it->second) valore[cv.first] = cv.second;
        for (size_t i = 0; i < p.ingressi.size(); i++) {
            if (valore[i].empty()) { di("errore: ingresso " + p.ingressi[i].nome + " senza valore al ciclo " + std::to_string(ciclo)); return 1; }
            for (size_t j = 0; j < p.ingressi[i].parole.size(); j++)
                for (auto &q : p.ingressi[i].parole[j]) { m->v(q.core, q.r) = valore[i][j]; m->c(q.core, q.r) = 0; }
        }
        try {
            m->vcycle();
        } catch (Errore &e) {
            di("errore Vcycle " + std::to_string(ciclo) + ": " + e.testo);
            return 1;
        } catch (std::exception &e) {
            di("errore Vcycle " + std::to_string(ciclo) + ": errore interno del modello C++: " + e.what());
            return 1;
        }
        if (senza_hash) continue;
        m->stato(buf.data());
        Sha256 h;
        uint8_t zero = 0;
        h.agg("U", 1);
        for (auto &x : uscite) { h.agg(x.nome.data(), x.nome.size()); h.agg(&zero, 1); h.agg(&buf[x.inizio], 2 * x.n); }
        h.agg("S", 1);
        for (auto &x : resto) { h.agg(x.nome.data(), x.nome.size()); h.agg(&zero, 1); h.agg(&buf[x.inizio], 2 * x.n); }
        printf("%ld %s\n", ciclo, h.fine().c_str());
        if (fotografie.count(ciclo)) {
            for (auto *lista : {&uscite, &resto})
                for (auto &x : *lista) {
                    std::string hx;
                    for (char ch : x.nome) { char b[3]; snprintf(b, 3, "%02x", (unsigned char)ch); hx += b; }
                    printf("stato %ld %s", ciclo, hx.empty() ? "-" : hx.c_str());
                    for (size_t j = 0; j < x.n; j++) printf(" %04x", buf[x.inizio + j]);
                    printf("\n");
                }
        }
    }
    double s = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    fprintf(stderr, "corri: %ld Vcycle in %.3f s (%.1f Vcycle/s), VCPL %d, %zu core, %zu istruzioni per Vcycle\n", N, s,
            N / s, p.vcpl, p.fc.size(), p.em.size());
    return 0;
}
