// A tape of the messages between UVM and the engine (uvm-attach/link.h).
//   tape record FILE LISTEN ENGINE       stands between the two programs, passes every message on as it is, and writes them all in FILE
//   tape play FILE LISTEN [WAIT_US]      takes the place of the engine: every question must be the one of the tape, byte for byte, and gets the answer of the tape,
//                                        WAIT_US later (only the runs of the chip wait). It shows that two programs ask the same things, and it times UVM in seconds.
//   tape turned FILE LISTEN QUESTION     play, with one bit of that question of the tape turned: the comparison must see it
// Exit: 0 the whole tape went by, 3 a question is not the one of the tape, 4 the link broke, 1 anything else. The tape holds state of the chip: never in the repository.
#include "link.h"
#include <cstdio>
#include <cstdlib>
#include <memory>
using namespace fnx_link;

namespace {
bool raw_take(Socket &s, std::vector<char> &b) {            // head and words, as they are
    Head h;
    if (!s.full(&h, sizeof h)) return false;
    if (h.magic != MAGIC || h.words > (1u << 26)) throw Broken{"not a message"};
    b.resize(sizeof h + 4ul * h.words);
    memcpy(b.data(), &h, sizeof h);
    if (h.words && !s.full(b.data() + sizeof h, 4ul * h.words)) throw Broken{"closed in the middle of a message"};
    return true;
}
void raw_give(Socket &s, const std::vector<char> &b) {
    for (size_t k = 0; k < b.size();) {
        const ssize_t r = send(s.fd, b.data() + k, b.size() - k, MSG_NOSIGNAL);
        if (r < 0 && errno == EINTR) continue;
        if (r <= 0) throw Broken{"the other program is gone"};
        k += (size_t)r;
    }
}
Head head_of(const std::vector<char> &b) { Head h; memcpy(&h, b.data(), sizeof h); return h; }
int wait_for_one(const char *path) {
    const int l = socket(AF_UNIX, SOCK_STREAM, 0);
    const auto a = address(path);
    unlink(path);
    if (l < 0 || bind(l, (const sockaddr *)&a, sizeof a) || listen(l, 1)) throw Broken{std::string("cannot listen on ") + path};
    pollfd p{l, POLLIN, 0};
    const int fd = poll(&p, 1, 120000) == 1 ? accept(l, nullptr, nullptr) : -1;       // UVM may have ended before it connects
    unlink(path); close(l);
    if (fd < 0) throw Broken{"nobody came"};
    return fd;
}
int record(const char *file, const char *here, const char *engine) {
    Socket uvm, eng;
    uvm.wait_ms = eng.wait_ms = 3600000;
    std::unique_ptr<FILE, int (*)(FILE *)> f(fopen(file, "wb"), fclose);
    if (!f) throw Broken{std::string("cannot write ") + file};
    uvm.fd = wait_for_one(here);
    const auto a = address(engine);
    eng.fd = socket(AF_UNIX, SOCK_STREAM, 0);
    for (int i = 0; connect(eng.fd, (const sockaddr *)&a, sizeof a); i++) { if (i > 15000) throw Broken{"no engine"}; usleep(20000); }
    std::vector<char> q, r;
    long n = 0;
    while (raw_take(uvm, q)) {
        raw_give(eng, q);
        if (!raw_take(eng, r)) throw Broken{"the engine closed"};
        if (fwrite(q.data(), q.size(), 1, f.get()) != 1 || fwrite(r.data(), r.size(), 1, f.get()) != 1) throw Broken{"cannot write the tape"};
        raw_give(uvm, r);
        n++;
        if (head_of(q).kind == BYE) { if (fflush(f.get())) throw Broken{"cannot write the tape"}; printf("TAPE recorded %ld questions\n", n); return 0; }
    }
    throw Broken{"UVM closed without saying goodbye"};
}
int play(const char *file, const char *here, long wait_us, long turned) {
    std::unique_ptr<FILE, int (*)(FILE *)> f(fopen(file, "rb"), fclose);
    std::vector<std::vector<char>> tape;
    Head h;
    while (f && fread(&h, sizeof h, 1, f.get()) == 1) {     // questions and answers in turn, all in memory before UVM starts
        std::vector<char> b(sizeof h + 4ul * h.words);
        memcpy(b.data(), &h, sizeof h);
        if (h.words && fread(b.data() + sizeof h, 4ul * h.words, 1, f.get()) != 1) throw Broken{"the tape is cut"};
        tape.push_back(std::move(b));
    }
    if (tape.empty() || tape.size() % 2 || head_of(tape[tape.size() - 2]).kind != BYE) throw Broken{"not a whole tape"};
    const long all = (long)tape.size() / 2;
    if (turned >= 0) { auto &b = tape.at(2 * (size_t)turned); b[b.size() / 2] ^= 4; }
    Socket uvm;
    uvm.wait_ms = 600000;
    uvm.fd = wait_for_one(here);
    std::vector<char> q;
    unsigned long long bytes = 0;
    long n = 0;
    while (raw_take(uvm, q)) {
        if (n == all) { printf("TAPE DIFFERENT one question more than the %ld of the tape\n", all); return 3; }
        const auto &want = tape[2 * (size_t)n];
        if (q != want) {
            size_t p = 0;
            while (p < std::min(q.size(), want.size()) && q[p] == want[p]) p++;
            printf("TAPE DIFFERENT question %ld (kind %u, %zu bytes; in the tape kind %u, %zu bytes), from byte %zu on\n", n, head_of(q).kind, q.size(), head_of(want).kind, want.size(), p);
            return 3;
        }
        bytes += q.size();
        if (wait_us && head_of(q).kind == RUN) usleep((useconds_t)wait_us);
        raw_give(uvm, tape[2 * (size_t)n + 1]);
        n++;
        if (head_of(q).kind == BYE) { if (n != all) { printf("TAPE DIFFERENT only %ld questions of %ld\n", n, all); return 3; } printf("TAPE SAME %ld questions, %llu bytes\n", n, bytes); return 0; }
    }
    printf("TAPE DIFFERENT UVM closed after %ld questions of %ld\n", n, all);
    return 3;
}
}  // namespace

int main(int argc, char **argv) {
    const std::string what = argc > 1 ? argv[1] : "";
    setvbuf(stdout, nullptr, _IOLBF, 0);
    try {
        if (what == "record" && argc == 5) return record(argv[2], argv[3], argv[4]);
        if (what == "play" && (argc == 4 || argc == 5)) return play(argv[2], argv[3], argc == 5 ? atol(argv[4]) : 0, -1);
        if (what == "turned" && argc == 5) return play(argv[2], argv[3], 0, atol(argv[4]));
    } catch (Broken &x) { fprintf(stderr, "TAPE LINK: %s\n", x.text.c_str()); return 4; }
    catch (std::exception &x) { fprintf(stderr, "TAPE: %s\n", x.what()); return 1; }
    fprintf(stderr, "usage: see tape.cpp\n");
    return 1;
}
