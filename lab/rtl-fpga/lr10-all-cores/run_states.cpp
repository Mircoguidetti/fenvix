// Runs a compiled program (.fnxm) from the random states written by states.py and compares every register, output and memory word
// after every cycle with the right answers in the same file; stops at the first difference. For faults the comparison of a whole
// program does not see: the .fnxm is the one lr10-program/faults.py changed. The engine is the fast one of run_model.cpp, included as it is.
//
// Usage: run_states PROGRAM.fnxm STATES      exit 0 equal at every cycle; 1 different, or refused by the model; 4 no comparison was made
#define main run_model_main
#include "../lr10-program/run_model.cpp"
#undef main

int main(int argc, char **argv) {
    if (argc != 3) { fprintf(stderr, "usage: run_states PROGRAM.fnxm STATES\n"); return 4; }
    int64_t cycle = 0;
    try {
        std::string text = slurp(argv[1]);
        std::ifstream s(argv[2], std::ios::binary);
        int64_t head[4] = {};
        s.read((char *)head, sizeof head);
        if (!s || head[0] != 0x53455441545358 || head[1] < 1) throw Trouble{"not a file of states.py"};
        Programma read;
        try { read = leggi(text); } catch (Errore &e) { throw Trouble{"not a whole .fnxm: " + e.testo}; }      // a cut file is not a fault seen
        Macchina m(std::move(read));
        const Programma &p = m.p;
        size_t registers = 0;
        for (auto &x : p.registri) registers += x.parole.size();
        if ((size_t)head[2] != registers || (size_t)head[3] != m.parole_stato()) throw Trouble{"the states belong to another program"};
        const Ingresso *input[4] = {};
        const char *names[4] = {"reset", "load_en", "load_addr", "load_data"};
        for (auto &x : p.ingressi) for (int i = 0; i < 4; i++) if (x.nome == names[i]) input[i] = &x;
        for (auto *x : input) if (!x) throw Trouble{"an input is missing"};
        Fast f(m, 1);
        std::vector<uint16_t> given(registers), right((size_t)head[3]), found((size_t)head[3]);
        for (; cycle < head[1]; cycle++) {
            char set = 0;
            uint64_t value[4];
            s.read(&set, 1);
            if (set) {
                s.read((char *)given.data(), (long)(2 * registers));
                size_t i = 0;
                for (auto &x : p.registri) {
                    for (size_t j = 0; j < x.parole.size(); j++) {
                        auto put = [&](const Posto &q) { m.v(q.core, q.r) = given[i + j]; m.c(q.core, q.r) = 0; };
                        put(x.parole[j]);
                        for (auto &copy : x.copie) put(copy[j]);
                    }
                    i += x.parole.size();
                }
            }
            s.read((char *)value, sizeof value);
            s.read((char *)right.data(), (long)(2 * right.size()));
            if (!s) throw Trouble{"the file of states is short"};
            for (int n = 0; n < 4; n++)
                for (size_t i = 0; i < input[n]->parole.size(); i++)
                    for (auto &q : input[n]->parole[i]) { m.v(q.core, q.r) = (uint16_t)(value[n] >> (16 * i)); m.c(q.core, q.r) = 0; }
            if (cycle) f.cycle(); else m.controllato();       // the first cycle checks the static rules, as in run_model
            m.fine();
            m.stato(found.data());
            if (found != right) {
                size_t at = (size_t)(std::mismatch(found.begin(), found.end(), right.begin()).first - found.begin()), words = 0, i = 0;
                for (size_t j = 0; j < found.size(); j++) words += found[j] != right[j];
                std::string name;
                for (auto *list : {&p.registri, &p.uscite}) for (auto &x : *list) { if (at >= i && at < i + x.parole.size()) name = x.nome; i += x.parole.size(); }
                for (auto &x : p.memorie) { size_t n = (size_t)x.prof * x.ppv; if (at >= i && at < i + n) name = x.nome; i += n; }
                printf("DIFFERENT: cycle %ld, %zu words, first in %s\n", (long)cycle, words, name.c_str());
                return 1;
            }
        }
        if (s.peek() != EOF) throw Trouble{"the file of states is long"};
        printf("EQUAL: %ld cycles, %zu words of registers, outputs and memories at each\n", (long)head[1], right.size());
        return 0;
    } catch (Trouble &t) {
        printf("TROUBLE at cycle %ld, no comparison: %s\n", (long)cycle, t.text.c_str());
        return 4;
    } catch (Errore &e) {
        printf("STOPPED at cycle %ld: %s\n", (long)cycle, e.testo.c_str());
        return 1;
    }
}
