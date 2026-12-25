// The messages between the program of the engine and the program of UVM. Always a question from UVM and one answer.
//   HELLO  text, one name a line: "stop OUTPUT", "pulse INPUT", "input INPUT", "status REGISTER", "register REGISTER", "memory MEMORY",
//          "removed REGISTER" (only for the comparison with Verilator: the converter took it as 0).
//          Answer, 2 words a line: width, depth (0: not a memory; width 0: there is no such name)
//   RUN    4 words (struct Run), the inputs in the order of HELLO, then the writes, 4 words each: memory, place, low, high.
//          Answer: 1 if stopped by the output "stop", 0 if the cycles are over; then the status registers, in the order of HELLO
//   READ   2 words each: line of HELLO (register or memory), place. Answer: the values
//   BYE    the run is over. Answer: nothing inside
// Values are in words of 32 bits, lowest first. A place in a memory is the one of the converted chip: an array declared [N] is the other way round.
#pragma once
#include <cerrno>
#include <chrono>
#include <cstdint>
#include <cstring>
#include <poll.h>
#include <string>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>
#include <vector>

namespace fnx_link {
enum Kind : uint32_t { HELLO = 1, RUN, READ, BYE };
constexpr uint32_t MAGIC = 0x464e5841;
struct Head { uint32_t magic, kind, number, words; uint64_t cycles, sum; };       // number: of the question; cycles: done by the chip so far
struct Run { uint32_t cycles, stop, pulse, writes; };       // stop: 0 = do not look at it; pulse: that input is 1 in the first cycle, then 0
struct Message { Head head{}; std::vector<uint32_t> words; };
struct Broken { std::string text; };

inline uint64_t sum_of(Head h, const std::vector<uint32_t> &w) {
    uint64_t s = 0xcbf29ce484222325ull;
    auto add = [&](uint64_t x) { s = (s ^ x) * 0x100000001b3ull; s ^= s >> 32; };
    add(h.magic); add(h.kind); add(h.number); add(h.words); add(h.cycles);
    for (uint32_t x : w) add(x);
    return s;
}
struct Socket {
    int fd = -1;
    int wait_ms = 60000;                    // the longest run between two stops is about 4,100 cycles
    bool full(void *p, size_t n) {          // false: the other side has closed before the first byte
        const auto end = std::chrono::steady_clock::now() + std::chrono::milliseconds(wait_ms);
        size_t got = 0;
        while (got < n) {
            pollfd q{fd, POLLIN, 0};
            const long left = std::chrono::duration_cast<std::chrono::milliseconds>(end - std::chrono::steady_clock::now()).count();
            const int r = left > 0 ? poll(&q, 1, (int)left) : 0;
            if (r == 0) throw Broken{"no message for " + std::to_string(wait_ms) + " ms"};
            if (r < 0) { if (errno == EINTR) continue; throw Broken{"poll"}; }
            const ssize_t k = read(fd, (char *)p + got, n - got);
            if (k == 0) { if (!got) return false; throw Broken{"the other program closed in the middle of a message"}; }
            if (k < 0) { if (errno == EINTR) continue; throw Broken{"the other program is gone"}; }
            got += (size_t)k;
        }
        return true;
    }
    bool take(Message &m) {
        if (!full(&m.head, sizeof m.head)) return false;
        if (m.head.magic != MAGIC || m.head.words > (1u << 26)) throw Broken{"not a message"};
        m.words.resize(m.head.words);
        if (m.head.words && !full(m.words.data(), 4 * m.words.size())) throw Broken{"the other program closed in the middle of a message"};
        return true;
    }
    void give(Message &m, bool fresh_sum = true) {
        m.head.magic = MAGIC; m.head.words = (uint32_t)m.words.size();
        if (fresh_sum) m.head.sum = sum_of(m.head, m.words);
        std::vector<char> b(sizeof m.head + 4 * m.words.size());
        memcpy(b.data(), &m.head, sizeof m.head);
        if (!m.words.empty()) memcpy(b.data() + sizeof m.head, m.words.data(), 4 * m.words.size());
        for (size_t k = 0; k < b.size();) {
            const ssize_t r = send(fd, b.data() + k, b.size() - k, MSG_NOSIGNAL);
            if (r < 0 && errno == EINTR) continue;
            if (r <= 0) throw Broken{"the other program is gone"};
            k += (size_t)r;
        }
    }
};
inline sockaddr_un address(const std::string &path) {
    sockaddr_un a{};
    a.sun_family = AF_UNIX;
    if (path.size() >= sizeof a.sun_path) throw Broken{"path of the socket too long"};
    memcpy(a.sun_path, path.c_str(), path.size() + 1);
    return a;
}
}  // namespace fnx_link
