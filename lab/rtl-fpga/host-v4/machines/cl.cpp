// The whole CL (`fnx_cl_f2`, every FPGA one of its own) in Verilator, under src/cl.c, src/aws.c and exchange-shell's exchange_platform.c as they are:
// here are the AWS SDK and the few calls to the system that they make. Below: the fake shell of phase 3 (fase3/banco/piattaforma_cl.cpp) for
// BAR0 and the DMA, the fake host memory with the referee of the bus (scambio-pcim/bench/memory.h) for the rings. Built by tests/circuit.py.
//
// There is one clock only, the cycles of the simulation, seen as 250 ns each: what waits 1 ms waits 4,000 cycles. No exception: these
// functions are called by C. What is wrong is written in `wrong`, and from then on every access fails.
#include "Vfnx_cl.h"
#include "verilated.h"
#include "../include/fnx_cl.h"
#include "../include/fnx_v4_map.h"
#include "memory.h"
#include "piattaforma.h"
#include "piattaforma_cl.h"
#include <algorithm>
#include <fpga_dma_mem.h>
#include <fpga_mgmt.h>
#include <fpga_pci.h>
#include <csignal>
#include <linux/magic.h>
#include <memory>
#include <sys/stat.h>
#include <sys/vfs.h>
#include <unistd.h>

double sc_time_stamp() { return 0; }

namespace {
constexpr int NS = 250;                                             // of a cycle
constexpr int FILES = 100000;                                       // the first number of a file of the DMA: + 16 * slot + 1 if it comes from the card
constexpr uint32_t EXCHANGE = V4_CL_EXCHANGE;
enum { NONE, STUCK, WRITE_ERROR, READ_ERROR, COMMAND, CL_ERROR, DEAD, REFUSED, BELL, CLOCK };          // what can go wrong during a run

struct Bench {
    int lead, all, used, a, pace;                                   // lead: slots before the first one, without the exchange
    bool cleared;                                                   // those slots: nothing loaded, or an AFI without the exchange
    Rng rng;
    Memory mem;
    std::vector<std::unique_ptr<Vfnx_cl>> x;
    std::vector<Vfnx_cl *> pointers;
    std::string dir, lock, wrong;
    int only = -1;                                                  // the FPGA whose clock runs, -1: all
    uint64_t bus_from = 0, jump = 0;                                // before that cycle the outputs of a CL just reset are anything; ns skipped
    uint16_t session = 0;
    bool on[8] = {}, stopped[8] = {};
    uint64_t held[8] = {};                                          // cycles in which the machine had a line for the exchange, which had no room
    std::vector<uint32_t> lengths;
    uint32_t n = 0;                                                 // the last N written in FPGA 0
    uint64_t calls = 0, resets = 0, cleaned = 0;                    // cleaned: when the errors of a CL were last cleared, ns
    int trouble = NONE, countdown = 0, victim = 0, drop = 0, half = 0, refuse = 0, fail = 0;
    int says_for = 0;                                               // reads, 0: always
    uint32_t says = 0;                                              // the same for the clock of its cores
    uint32_t identity = 0, version = 0;                             // not 0: what the CL of FPGA `other` says it is
    int other = 0;
    int files = 0;                                                  // of the DMA, and BAR0: open
    enum { WRITES = 1, READS = 2 };
    int lose = 0;                                                   // accesses that the CL does not answer in time, see bench_lose
    int64_t lose_after = 0;
    uint64_t lose_ns = 0, lose_until = 0, lost = 0;
    uint32_t lost_at = 0;
    uint64_t pattern = 0;                                           // see bench_pattern
    uint32_t odds = 0, words_before = 0;
    uint64_t accesses[2] = {};                                      // reads, writes
    uint32_t old = 0, written = 0;                                  // what there was where the last write to BAR0 went
    int overtaken = 0;                                              // the FPGA of that write, + 1, until something is read
    bool at_words = false;                                          // the last register read is the count of the words
    int late = 0;                                                   // see bench_late
    int late_now = 0;
    bool part_gone = false;                                         // a read that is going to fail has already given something
    uint32_t words = 0;
    bool was_reset[8] = {}, was_cleared[8] = {};                    // since the exchange was last turned on: the cores, the errors
    uint64_t happened = 0, looked[8] = {};                          // cycle of the trouble; of the last look at the errors of the exchange
    bool dead[8] = {}, refused = false;
    uint64_t false_bell = 0;
    int64_t fill_at_start = 0;                                      // see bench_fill_at_start
    int filled = -1;
#ifdef TWO_CLOCKS
    // The clock of the cores, one for each FPGA with a frequency and a phase of its own, as the bench of the circuit does (cl-v4-clock/bench/
    // clock_cores.py): times in ps, every edge up to 1 % early or late. The generator: in reset, or broken, no `locked` and sooner or later no
    // clock; it is good again 0.1-0.4 ms after its reset (CL.md §2), that here are 400-1,500 cycles
    uint64_t ready = 400;
    struct Clock { uint64_t shell = 4000, core = 1, stops = 0, locks = 0; double period = 5000; bool runs = true, broken = false; };
    Clock clocks[8];
    void cores_until_shell(int f) {
        Clock &c = clocks[f];
        auto &v = *x[f];
        if (v.mmcm_rst) {
            if (v.locked) c.stops = c.shell;
            v.locked = 0, c.broken = false, c.locks = c.shell + ready * 4000;
        } else if (!v.locked && !c.broken && c.shell > c.locks) {
            v.locked = 1, c.stops = 0;
            if (!c.runs) c.runs = true, c.core = c.shell - 3999;
        }
        if (c.stops && c.shell > c.stops) c.runs = false;
        for (; c.runs && c.core <= c.shell; c.core += (uint64_t)(c.period * (0.99 + 0.02 * (double)rng(1 << 20) / (1 << 20)))) {
            v.contextp()->time(c.core);
            v.clk_core = 1;
            v.eval();
            if (!f) core_cycles++;
            v.clk_core = 0;
            v.eval();
        }
        v.contextp()->time(c.shell);
        c.shell += 4000;
    }
    void lose_clock(int f) {
        x[f]->locked = 0;
        clocks[f].broken = true;
        clocks[f].stops = clocks[f].shell + 1 + rng(3) * rng(400000);
    }
    bool no_clock(int f) { return clocks[f].broken || !x[f]->locked; }
    void connect_shell() {                                          // again: it forgets the error that the circuit has answered with
        for (auto &v : x) {
            v->pcis_awvalid = v->pcis_wvalid = v->pcis_arvalid = 0;
            v->pcis_bready = v->pcis_rready = 1;
        }
        for (int i = 0; i < 400; i++) step();                       // the false shell gives up at the first answer: the others are still to come
        finta_collega(all, pointers.data(), [](void *q, int f) { auto &b = *(Bench *)q; if (b.only >= 0) b.alone(f); else b.step(); }, this);
        finta_opzioni(rng.g(), 0);
    }
#else
    void cores_until_shell(int) {}
    void lose_clock(int) { bad("this circuit has one clock only"); }
    bool no_clock(int) { return false; }
    void connect_shell() {}
#endif
    uint64_t core_cycles = 0;                                       // of FPGA 0, on its own clock
    int64_t clock_after = 0;                                        // see bench_lose_clock
    int clock_of = -1;
    int stagger = 0;                                                // cycles between the start of an FPGA and that of the next one

    Bench(int lead_, bool cleared_, int all_, int used_, int a_, uint64_t seed, const Timing &t, int pace_)
        : lead(lead_), all(all_), used(used_), a(a_), pace(pace_), cleared(cleared_), rng(seed), mem((size_t)9 * XS_PAGE, 0x4000000000ull, rng) {
        Verilated::time(0);
        Verilated::randReset(2);
        Verilated::randSeed((int)(seed % 0x7FFFFFFE) + 1);
        mem.t = t;
        for (auto &b : mem.m) b = (uint8_t)rng.g();
        for (int f = 0; f < all; f++) {
            x.emplace_back(new Vfnx_cl);
            pointers.push_back(x[f].get());
        }
        char name[] = "/tmp/host-v4-cl-XXXXXX";
        if (!mkdtemp(name)) { bad("mkdtemp"); return; }
        dir = name;
        if (pipe(tube)) bad("pipe");
        lock = dir + "/lock";
#ifdef TWO_CLOCKS
        Verilated::fatalOnError(false);
        const double mhz = 170 + (double)rng(80001) / 1000;         // whatever its register says
        for (int f = 0; f < all; f++) {
            clocks[f].period = 1e6 / mhz * (1 + ((double)rng(101) - 50) * 1e-6), clocks[f].core = 1 + rng(6000);
            x[f]->clk = x[f]->clk_core = 0, x[f]->locked = 1;
            x[f]->eval();
        }
#endif
        load_afi();
        finta_collega(all, pointers.data(), [](void *q, int f) { auto &b = *(Bench *)q; if (b.only >= 0) b.alone(f); else b.step(); }, this);
        finta_opzioni(seed, 0);
    }
    ~Bench() {
        for (auto &v : x) v->final();
        for (int fd : tube) close(fd);
        if (!dir.empty() && system(("rm -rf " + dir).c_str())) perror("rm");
    }
    void bad(const std::string &s) { if (wrong.empty()) wrong = "cycle " + std::to_string(mem.cycle) + ": " + s; }

    // ---- the machine room
    std::string device(int slot) const { char s[40]; snprintf(s, sizeof s, "/0000:%02x:00.0", 0x34 + slot); return dir + s; }
    // an AFI just loaded: the reset pin of the shell, memory and bus master off in the PCI configuration, whatever in the unused inputs
    void load_afi() {
        for (auto &v : x) {
            v->rst_n = 0;
            v->ocl_awvalid = v->ocl_wvalid = v->ocl_bready = v->ocl_arvalid = v->ocl_rready = 0;
            v->pcis_awvalid = v->pcis_wvalid = v->pcis_bready = v->pcis_arvalid = v->pcis_rready = 0;
        }
        bus_from = mem.cycle + 6;
        for (int i = 0; i < 6; i++) step();
#ifdef TWO_CLOCKS
        for (int f = 0; f < all; f++) {                             // the generator is ready 0.1 ms later, 0.4 at most (CL.md §2)
            if (x[f]->locked) clocks[f].stops = 0;
            x[f]->locked = 0, clocks[f].broken = false, ready = rng.between(400, 1500), clocks[f].locks = clocks[f].shell + ready * 4000;
        }
#endif
        for (auto &v : x) v->rst_n = 1;
        for (int f = 0; f < all; f++) mem.p[f] = Memory::Port();    // what the image before was waiting for: the shell ends it
        for (int i = 0; i < 4; i++) step();
        for (int s = 0; s < lead + all; s++) {
            uint8_t c[64] = {0};
            mkdir(device(s).c_str(), 0700);
            FILE *o = fopen((device(s) + "/config").c_str(), "w");
            if (!o || fwrite(c, 1, 64, o) != 64 || fclose(o)) bad("config");
        }
        for (int f = 0; f < 8; f++) on[f] = false, stopped[f] = true;
    }
    bool bus_master(int f) const {
        uint8_t c[8] = {0};
        FILE *i = fopen((device(lead + f) + "/config").c_str(), "r");
        if (!i) return false;
        bool good = fread(c, 1, 8, i) == 8 && (c[4] & 6) == 6;
        fclose(i);
        return good;
    }

    // ---- time
    uint64_t now() const { return mem.cycle * NS + jump; }
    void alone(int f) {                                             // one cycle of FPGA f, with the bus still: for the long loads
        clock_goes_away();
        cores_until_shell(f);
        auto &v = *x[f];
        v.clk = 0;
        v.m_awready = v.m_wready = v.m_arready = v.m_bvalid = v.m_rvalid = 0;
        v.eval();
        v.clk = 1;
        v.eval();
    }
    void step() {
        mem.advance();
        clock_goes_away();
        if (trouble == BELL && happened) memcpy(&mem.m[(size_t)8 * XS_PAGE + fnxs_bell_offset(a) + 8 * (size_t)victim], &false_bell, 8);
        if (mem.on) for (int f = 0; f < used; f++) {                // the referee must know what the host has read
            uint64_t v;
            memcpy(&v, &mem.m[(size_t)f * XS_PAGE + fnxs_bell_offset(a) + 8 * (size_t)f], 8);
            if (v >> 48 == session) mem.host_bell(f, v);
        }
        if (trouble == STUCK && !happened && --countdown <= 0) mem.aw_shut = mem.w_shut = true, happened = mem.cycle;
        for (int f = 0; f < all; f++) {
            cores_until_shell(f);
            auto &v = *x[f];
            v.clk = 0;
            mem.drive(f, &v);
            v.eval();
            if (mem.cycle > bus_from) {
                mem.sample(f, &v);
                if (v.fixed_bad) bad("a signal tied to 0 moves");
                held[f] += v.held;
            }
            v.clk = 1;
            v.eval();
        }
        if (!happened && ((trouble == WRITE_ERROR && mem.p[victim].spoil_w < 0) || (trouble == READ_ERROR && mem.p[victim].spoil_r < 0))) happened = mem.cycle;
        if (mem.errors) bad("bus: " + mem.first_error);
        for (auto &v : x) if (v->contextp()->gotError()) bad("an $error of the circuit or of the generator of the clock: see the output");
    }
    void relax() {
        for (uint64_t i = 1 + rng(pace); i; i--) step();
        if (lost && at_words) jump += 5000000;                      // it waits for words that do not come, 100 ms: in less steps
        if (happened || --countdown > 0) return;
        if (trouble == COMMAND && access(victim, V4_CL_DIRECT + 4 * V4_R_STATE) == V4_RUNNING) {                // a command to a machine that runs
            pf_ocl_scrivi(V4_CL_DIRECT + 4 * V4_R_VCPL, 7);
            if (access(victim, V4_CL_DIRECT + 4 * V4_R_ERRORS)) happened = mem.cycle;
        } else if (trouble == CL_ERROR) half_a_word(victim), happened = mem.cycle;
        else if (trouble == DEAD) dead[victim] = true, happened = mem.cycle;
        else if (trouble == CLOCK) bench_clock(rng(3000)), happened = mem.cycle;
        else if (trouble == REFUSED) refused = true, happened = mem.cycle;
        else if (trouble == BELL) {                                 // the bell of the victim, in the memory of the host, says that it has sent more than a ring holds
            memcpy(&false_bell, &mem.m[(size_t)8 * XS_PAGE + fnxs_bell_offset(a) + 8 * (size_t)victim], 8);
            false_bell = (uint64_t)session << 48 | (false_bell & 0xffffff000000) | ((false_bell + (2u << a)) & 0xffffff);
            happened = mem.cycle;
            step();
        }
    }

    void clock_goes_away() { if (clock_of >= 0 && --clock_after < 0) lose_clock(clock_of), clock_of = -1; }
    void bench_clock(int64_t after) { clock_of = victim, clock_after = after; }

    // ---- what the program does
    uint32_t access(int f, uint32_t offset) {
        uint32_t v = 0;
        if (pf_scegli(f) || pf_ocl_leggi(offset, &v)) bad(std::string("OCL: ") + finta_errore());
        return v;
    }
    void half_a_word(int f) {                                       // a lane of the PCIS written by half: bit 0 of the errors of the CL
        uint32_t w = 5;
        if (pf_scegli(f) || pf_bar4_scrivi(8, &w, 4)) bad(std::string("PCIS: ") + finta_errore());
    }
    // the shell ends by itself an access that has waited too long: what is written is thrown away, what is read is all ones, and nobody says so
    bool loses(bool write, uint32_t offset) {
        accesses[write]++;
        const bool bit = pattern & 1;
        pattern >>= 1;
        lost += bit;
        if (!bit) {
            if (!(lose & (write ? WRITES : READS)) || lose_after-- > 0) return false;
            if (lost && (odds ? !rng.chance(1, odds) : !lose_ns || now() > lose_until)) return false;
        }
        if (!lost++) lost_at = offset | (uint32_t)write << 31, lose_until = now() + lose_ns;
        for (int i = 0; i < 8; i++) step();
        return true;
    }
    int peek(int slot, uint32_t offset, uint32_t *v) {
        const int f = slot - lead;
        sigset_t blocked;
        if (pthread_sigmask(SIG_SETMASK, nullptr, &blocked) || sigismember(&blocked, SIGALRM)) bad("the signals are still blocked after a DMA");
        calls++;
        at_words = offset == V4_CL_WORDS;
        *v = 0;
        if (f < 0) return 0;                                        // an AFI without the exchange
        if (!wrong.empty() || refused) return 1;
        if (dead[f] || loses(false, offset)) return *v = UINT32_MAX, 0;
        const uint64_t before = old;                                // sometimes a read overtakes the write just before it
        const bool overtakes = overtaken == f + 1 && offset == written && rng.chance(1, 4);
        *v = access(f, offset);
        overtaken = 0;
        if (overtakes) *v = (uint32_t)before;
        if (offset == V4_CL_ID && identity && f == other) *v = identity;
        if (offset == V4_CL_VERSION && version && f == other) *v = version;
        if (offset == V4_CL_CLOCK && says && f == other) {
            *v = says;
            if (says_for && !--says_for) says = 0;
        }
        if (offset == V4_CL_WORDS) *v += words_before;
        if (offset == V4_CL_WORDS && late_now) {                    // some looks later they are there; before the last one the host is still for 200 ms
            *v = words;
            if (!--late_now) jump += 200000000;
        }
        if (offset == EXCHANGE + 4 * FNXS_R_STATUS && (*v & ~(uint32_t)FNXS_IDLE) == FNXS_STOPPED) {
            if (!mem.is_empty(f)) bad("FPGA " + std::to_string(f) + " says it has stopped with something outstanding");
            stopped[f] = true;
            if (std::count(on, on + all, true) == 0 && std::count(stopped, stopped + all, false) == 0) mem.on = false;
        }
        if (offset == EXCHANGE + 4 * FNXS_R_ERRORS) looked[f] = mem.cycle;
        return !wrong.empty();
    }
    // an exchange just turned on writes where these registers say: here they are looked at in the circuit, all of them (SCAMBIO.md §3)
    void addresses(int f) {
        auto reg = [&](unsigned r) { return access(f, EXCHANGE + 4 * r); };
        auto at = [&](unsigned r, uint64_t want) {
            const uint64_t got = reg(r) | (uint64_t)reg(r + 1) << 32;
            if (got != want) bad("FPGA " + std::to_string(f) + " is turned on with an address that is not its own in register " + std::to_string(r));
        };
        auto page = [&](int i) { return mem.base + (uint64_t)i * XS_PAGE; };
        const uint64_t bells = fnxs_bell_offset(a);
        if (reg(FNXS_R_NUMBER) != ((uint32_t)f | (uint32_t)a << 8) || reg(FNXS_R_SESSION) != session) bad("FPGA " + std::to_string(f) + " is turned on with the number or the session of another");
        at(FNXS_R_BELL, page(f) + bells);
        for (int p = 0; p < 9; p++) {
            const unsigned r = FNXS_R_PARTICIPANT + 8 * (unsigned)p;
            const bool there = p == FNXS_HOST || (p < used && p != f);
            if ((reg(r + 6) & 1) != there) bad("FPGA " + std::to_string(f) + " is turned on with a participant that is not there, or without one that is");
            if (!there) continue;
            at(r, page(p) + fnxs_ring_offset(a, fnxs_place(f, p)));
            at(r + 2, page(f) + fnxs_ring_offset(a, fnxs_place(p, f)));
            at(r + 4, page(p) + bells);
        }
    }
    int poke(int slot, uint32_t offset, uint32_t v) {
        const int f = slot - lead;
        calls++;
        if (f < 0) { bad("write in a slot without the exchange"); return 1; }
        if (!wrong.empty() || refused) return 1;
        if (dead[f]) return 0;
        if (loses(true, offset)) {
            if (offset == V4_CL_ERRORS && was_reset[f] && !access(f, offset)) was_cleared[f] = true;     // there was nothing to clear
            return 0;
        }
        if (!f && offset == EXCHANGE + 4 * FNXS_R_CADENCE && refuse > 0) return refuse--, 1;       // the exchange would work without it too
        if (offset == EXCHANGE + 4 * FNXS_R_SESSION) session = (uint16_t)v;
        if (offset == EXCHANGE + 4 * FNXS_R_COMMAND) {
            if (v & 1) {
                if (f >= used) bad("an FPGA that is not of this program is turned on");
                if (!bus_master(f)) bad("bus master off");
                if (std::count(on, on + all, true) == 0) {
                    for (int i = 0; i < all; i++) {
                        if (!was_reset[i] || !was_cleared[i]) bad("the exchange is turned on, and FPGA " + std::to_string(i) + " has not been reset");
                        was_reset[i] = was_cleared[i] = false;
                    }
                    if (now() - cleaned < 1000000) bad("the exchange is turned on less than 1 ms after the last thing done to the cores");
                    uint64_t phys[9];
                    for (int i = 0; i < 9; i++) phys[i] = mem.base + (uint64_t)i * XS_PAGE;
                    mem.layout(used, a, 0, phys);
                    mem.on = true;
                }
                addresses(f);
                on[f] = true;
                stopped[f] = false;
            } else on[f] = false;
        }
        old = access(f, offset), written = offset, overtaken = f + 1;
        if (!f && offset == V4_CL_DIRECT + 4 * V4_R_N) n = v;
        if (!f && offset == V4_CL_DIRECT + 4 * V4_R_START) lengths.push_back(n);
        if (!f && offset == V4_CL_RESET && v) resets++;
        if (offset == V4_CL_ERRORS || offset == V4_CL_RESET) cleaned = now();
        if (offset == V4_CL_RESET && v) was_reset[f] = true;
        if (offset == V4_CL_ERRORS && was_reset[f]) was_cleared[f] = true;
        if (pf_scegli(f) || pf_ocl_scrivi(offset, v)) bad(std::string("OCL: ") + finta_errore());
        if (fill_at_start && f == used - 1 && offset == V4_CL_DIRECT + 4 * V4_R_START) {
            filled = fill(fill_at_start);
            fill_at_start = 0;
            return 1;
        }
        if (offset == V4_CL_DIRECT + 4 * V4_R_START && f < used - 1) for (int i = 0; i < stagger; i++) step();
        return !wrong.empty();
    }
    // every FPGA has a message for the host and no room (register 23 of the exchange grows) and its machine has waited for 200 cycles: 0 if
    // it happens within `limit` cycles, with a host that does nothing
    int fill(int64_t limit) {
        const uint64_t end = mem.cycle + (uint64_t)limit;
        std::fill(held, held + 8, 0);
        for (int f = 0; f < used;) {
            uint32_t c = access(f, EXCHANGE + 4 * 23);
            for (int i = 0; i < 200; i++) step();
            if (access(f, EXCHANGE + 4 * 23) >= c + 200 && held[f] >= 200) f++;
            else if (mem.cycle > end || !wrong.empty()) return 1;
        }
        return 0;
    }
    // can the kernel write in those pages? It is asked to put back a byte of each, that comes from there
    bool writable(void *data, size_t bytes) {
        for (char *p = (char *)data, c; p < (char *)data + bytes; p = (char *)(((uintptr_t)p | 4095) + 1)) {
            if (write(tube[1], p, 1) != 1) return false;
            if (read(tube[0], p, 1) != 1) return (void)!read(tube[0], &c, 1), false;
        }
        return true;
    }
    int tube[2] = {-1, -1};
    // the driver: now and then a signal interrupts it, or it moves less than it should
    ssize_t dma(int file, void *data, size_t bytes, uint64_t address, bool from_card) {
        const int f = (file - FILES) / 16 - lead;
        calls++;
        // the driver takes the pages of the program to write in them, also when it only reads them (cdev_sgdma.c, get_user_pages_fast(…, 1))
        if (!writable(data, bytes)) return errno = EFAULT, -1;
        if (f < 0 || f >= all || (file - FILES) % 16 != from_card) { bad("DMA on file " + std::to_string(file)); return -1; }
        if (bytes > 8192) bad("a DMA of " + std::to_string(bytes) + " bytes");      // PIANO.md 3: written here again, so that V4_DMA_MOST is looked at
        if (address % 8 || address >> 21 != (address + bytes - 1) >> 21) bad("a DMA over two spaces");
        if (!wrong.empty() || refused) return errno = EIO, -1;
        if (dead[f] && rng.chance(1, 4)) return errno = EIO, -1;
        // and in the middle: the driver says how many bytes have gone, and the error comes when it is asked for the rest (libxdma.c, `return done ? done : rv`)
        if (from_card && fail > 0) {
            if (bytes <= 8 || part_gone || rng.chance(1, 4)) {
                // what was not given is rubbish, not what the memory of the program held before: that could be the right value, left there by another read
                for (size_t i = 0; i < bytes / 8; i++) ((uint64_t *)data)[i] = ((address / 8 + i) * 0x9E37 + 0x5BAD) & 0xFFFF;
                return fail--, part_gone = false, errno = EIO, -1;
            }
            part_gone = true;
            bytes = 8 * (size_t)rng.between(1, bytes / 8 - 1);
        }
        // for the PCIe all goes well: what is read is all ones (AWS_Shell_Interface_Specification.md, "All PCIe cycles are terminated with non-error responses")
        if (no_clock(f)) return from_card ? memset(data, 0xFF, bytes) : data, (ssize_t)bytes;  // so says CL.md §2: the shell does not pass on the error of the CL
        if (dead[f]) return from_card ? memset(data, 0xFF, bytes) : data, (ssize_t)bytes;
        // a signal in the middle: the driver stops the engine, some words have gone, and it says ETIMEDOUT (libxdma.c). None if they are blocked
        sigset_t blocked;
        if (pthread_sigmask(SIG_SETMASK, nullptr, &blocked) || (!sigismember(&blocked, SIGALRM) && rng.chance(1, 16))) {
            if (pf_scegli(f) || pf_dma(from_card, data, std::min(bytes, (size_t)8), address)) bad(std::string("DMA: ") + finta_errore());
            return errno = ETIMEDOUT, -1;
        }
        if (!from_card && half > 0) half--, half_a_word(f);
        if (!from_card && drop > 0) return drop--, (ssize_t)bytes;    // it says that it has written, and nothing has arrived
        if (!from_card && late > 0) late--, words = access(f, V4_CL_WORDS) + words_before, late_now = (int)rng.between(1, 20);
        if (bytes > 8 && rng.chance(1, 8)) bytes = 8 * (size_t)rng.between(1, bytes / 8);
        only = rng.chance(1, 8) ? -1 : f;                           // most of the times the others stand still, to save time
        size_t from = bytes, to = bytes;                            // the words that are lost: all, or some
        if (loses(!from_card, 0x40000000)) {
            from = lose_ns || rng.chance(1, 4) ? 0 : 8 * (size_t)rng(bytes / 8);
            to = lose_ns || rng.chance(1, 2) ? bytes : 8 * (size_t)rng.between(from / 8 + 1, bytes / 8);
        }
        if (pf_scegli(f)) bad(std::string("DMA: ") + finta_errore());
        for (auto &p : {std::make_pair((size_t)0, from), std::make_pair(to, bytes)})
            if (p.first < p.second && pf_dma(from_card, (char *)data + p.first, p.second - p.first, address + p.first)) bad(std::string("DMA: ") + finta_errore());
        if (no_clock(f)) {                                          // it has gone away meanwhile
            if (wrong.find("resp diverso da OKAY") != std::string::npos) wrong.clear(), connect_shell();
            if (from_card) memset(data, 0xFF, bytes);
        }
        if (from_card) memset((char *)data + from, 0xFF, to - from);
        only = -1;
        return wrong.empty() ? (ssize_t)bytes : -1;
    }
};
Bench *B;

fpga_pci_resource_map sdk_device(int slot, int function) {
    fpga_pci_resource_map d;
    memset(&d, 0, sizeof d);
    d.bus = (uint8_t)(0x34 + slot);
    d.func = (uint8_t)function;
    return d;
}
}  // namespace

// ------------------------------------------------------------------ the AWS SDK (fpga_dma.h is not C++), and the system (bench_redirect.h)
extern "C" {
int fpga_mgmt_init(void) { return 0; }
int fpga_mgmt_close(void) { return 0; }
int fpga_pci_get_all_slot_specs(struct fpga_slot_spec *spec, int size) {
    for (int s = 0; s < B->lead + B->all && s < size; s++) for (int f = 0; f < 2; f++) spec[s].map[f] = sdk_device(s, f);
    return 0;
}
int fpga_mgmt_describe_local_image(int slot, struct fpga_mgmt_image_info *info, uint32_t) {
    info->status = slot < B->lead && B->cleared ? FPGA_STATUS_CLEARED : FPGA_STATUS_LOADED;
    info->spec.map[FPGA_APP_PF] = sdk_device(slot, 0);
    return 0;
}
int fpga_pci_attach(int slot, int, int, uint32_t, pci_bar_handle_t *h) { B->files++; *h = slot; return 0; }
int fpga_pci_detach(pci_bar_handle_t) { B->files--; return 0; }
int fpga_pci_peek(pci_bar_handle_t h, uint64_t offset, uint32_t *v) { return B->peek(h, (uint32_t)offset, v); }
int fpga_pci_poke(pci_bar_handle_t h, uint64_t offset, uint32_t v) { return B->poke(h, (uint32_t)offset, v); }
int fpga_dma_open_queue(int, int slot, int, bool is_read) { B->files++; return FILES + 16 * slot + is_read; }
int fpga_dma_mem_map(int fd, size_t, uint64_t *va, uint64_t *pa) {
    char link[64], path[600];
    snprintf(link, sizeof link, "/proc/self/fd/%d", fd);
    ssize_t n = readlink(link, path, sizeof path - 1);
    if (n < 0) return 1;
    path[n] = 0;
    const char *name = strrchr(path, '/') + 1;                      // ring-host, ring-<slot>
    const int i = !strcmp(name, "ring-host") ? 8 : atoi(name + 5) - B->lead;
    if (i < 0 || (i >= B->used && i != 8)) return B->bad(std::string("a ring that nobody needs: ") + name), 1;
    *va = (uint64_t)(uintptr_t)&B->mem.m[(size_t)i * XS_PAGE];
    *pa = B->mem.base + (uint64_t)i * XS_PAGE;
    memset((void *)(uintptr_t)*va, 0, 4);                           // like the real one
    return 0;
}
int fpga_dma_mem_unmap(uint64_t *va, size_t) { *va = 0; return 0; }
int bench_fstatfs(int, struct statfs *fs) { memset(fs, 0, sizeof *fs); fs->f_type = HUGETLBFS_MAGIC; fs->f_bsize = XS_PAGE; return 0; }
int bench_clock_gettime(clockid_t, struct timespec *t) { uint64_t n = B->now(); t->tv_sec = (time_t)(n / 1000000000); t->tv_nsec = (long)(n % 1000000000); return 0; }
int bench_clock_nanosleep(clockid_t, int, const struct timespec *t, struct timespec *) {
    const uint64_t until = (uint64_t)t->tv_sec * 1000000000 + (uint64_t)t->tv_nsec;
    if (std::count(B->dead, B->dead + 8, true) || (B->lost && until < B->now() + 100000)) { B->step(); if (B->now() < until) B->jump += until - B->now(); }     // a whole second for each: skipped
    while (B->now() < until) B->step();
    return 0;
}
ssize_t bench_pread(int fd, void *data, size_t n, off_t address) { return B->dma(fd, data, n, (uint64_t)address, true); }
ssize_t bench_pwrite(int fd, const void *data, size_t n, off_t address) { return B->dma(fd, (void *)data, n, (uint64_t)address, false); }
int bench_close(int fd) { return fd >= FILES ? B->files--, 0 : close(fd); }
void bench_pause(void) { B->relax(); }

// ------------------------------------------------------------------ for the tests
void *bench_new(int lead, int cleared, int all, int used, int a, uint64_t seed, const double *t, int pace) {
    Timing q;
    q.lr0 = (uint32_t)t[0]; q.lr1 = (uint32_t)t[1]; q.v1 = (uint32_t)t[2]; q.in_order = t[3] != 0; q.pieces = t[4] != 0; q.ready = (uint32_t)t[5]; q.measured = t[6] != 0;
    if (q.measured) { q.rate_r = 0.79; q.rate_w = 0.894; q.lw0 = q.lw1 = 52; }
    return B = new Bench(lead, cleared != 0, all, used, a, seed, q, pace);
}
void bench_free(Bench *b) { delete b; if (b == B) B = nullptr; }
const char *bench_wrong(Bench *b) { return b->wrong.c_str(); }
void bench_config(Bench *b, struct xs_config *c) {
    *c = xs_config{};
    c->fpgas = b->used;
    c->machine_fpgas = b->lead + b->all;
    c->a = b->a;
    c->ring_dir = c->pci_dir = b->dir.c_str();
    c->lock_path = b->lock.c_str();
}
void bench_pace(Bench *b, int pace) { b->pace = pace; }
void bench_relax(Bench *b) { b->relax(); }
void bench_stagger(Bench *b, int cycles) { b->stagger = cycles; }
void bench_pass(Bench *b, int cycles) { for (int i = 0; i < cycles; i++) b->step(); }
void bench_load_afi(Bench *b) { b->load_afi(); }
// 0: calls of the program; 1: cycles; 2: resets of the cores; 3: files of the DMA and BAR0 still open; 4, 5: its reads and writes, registers and DMA;
// 6: cycles of the cores of FPGA 0
uint64_t bench_count(Bench *b, int i) {
    if (i == 6) return b->core_cycles ? b->core_cycles : b->mem.cycle;
    return i > 3 ? b->accesses[i - 4] : i == 0 ? b->calls : i == 1 ? b->mem.cycle : i == 2 ? b->resets : (uint64_t)b->files;
}
long bench_lengths(Bench *b, uint32_t *out, long most) {
    long n = 0;
    for (uint32_t v : b->lengths) if (n < most) out[n++] = v;
    b->lengths.clear();
    return n;
}
void bench_trouble(Bench *b, int kind, int countdown, int victim) {
    b->trouble = kind; b->countdown = countdown; b->victim = victim; b->happened = 0;
    b->mem.aw_shut = b->mem.w_shut = b->refused = false;
    std::fill(b->dead, b->dead + 8, false);
    for (auto &p : b->mem.p) p.spoil_w = p.spoil_r = -1;
    if (kind == WRITE_ERROR) b->mem.p[victim].spoil_w = countdown;
    if (kind == READ_ERROR) b->mem.p[victim].spoil_r = countdown;
}
// did it happen? 2: yes, but so late that the program may not have seen it
int bench_happened(Bench *b) {
    if (!b->happened) return 0;
    if (b->trouble == STUCK) return b->mem.cycle > b->happened + 60000 ? 1 : 2;
    if (b->trouble == WRITE_ERROR || b->trouble == READ_ERROR) return b->looked[b->victim] > b->happened + 2000 ? 1 : 2;
    return 1;
}
// FPGA f loses the clock of its cores after so many cycles; it comes back when its AFI is loaded again. 0: this circuit has one clock only
int bench_lose_clock(Bench *b, int f, int64_t after) {
    b->clock_of = -1;
#ifdef TWO_CLOCKS
    if (f >= 0) b->clock_of = f, b->clock_after = after;
    return 1;
#else
    return (void)f, (void)after, 0;
#endif
}
void bench_clock_says(Bench *b, int f, uint32_t v, int reads) { b->other = f; b->says = v; b->says_for = reads; }
void bench_drop(Bench *b, int writes) { b->drop = writes; }         // the next blocks sent with the DMA are lost
void bench_fail(Bench *b, int reads) { b->fail = reads; b->part_gone = false; }           // the next reads with the DMA fail, on a card that is well
void bench_refuse(Bench *b, int writes) { b->refuse = writes; }     // the next times that the exchange is turned on, one of its registers cannot be written
void bench_half(Bench *b, int writes) { b->half = writes; }         // before each of the next blocks: an error of the CL
void bench_identity(Bench *b, int f, uint32_t identity, uint32_t version) { b->other = f; b->identity = identity; b->version = version; }
// after so many accesses of that kind (1: writes, 2: reads, 3: both), registers and DMA, the CL does not answer in time: to one if ns = 0, or for so long
void bench_lose(Bench *b, int kind, int64_t after, uint64_t ns) { b->lose = kind; b->lose_after = after; b->lose_ns = ns; b->lost = 0; b->lost_at = 0; b->odds = 0; }
// after the first one, one in `odds` is lost, until bench_lose is called again
void bench_scatter(Bench *b, uint32_t odds) { b->odds = odds; }
// of the next 64 accesses, those with their bit at 1 are lost; the words counted by the CL are so many more
void bench_pattern(Bench *b, uint64_t lost, uint32_t words) { b->pattern = lost; b->words_before = words; }
uint64_t bench_how_lost(Bench *b, uint32_t *at) { *at = b->lost_at; return b->lost; }          // how many; the first: register, or bit 30 for the DMA; bit 31: a write
void bench_late(Bench *b, int blocks) { b->late = blocks; }         // the words of the next blocks arrive just after the first look, and then the host is still for a while
void bench_error(Bench *b, int f) { b->half_a_word(f); }            // an error of the CL, now
// a word for a core, written with the address and command registers of CL.md §2 (nobody else uses them), while the cores are being reset: bit 4 of the errors of the CL
void bench_lost(Bench *b, int f) {
    for (auto &x : std::initializer_list<std::pair<uint32_t, uint32_t>>{{V4_CL_RESET, 1}, {0x10, 0}, {0x1C, 1}, {V4_CL_RESET, 0}})
        if (pf_scegli(f) || pf_ocl_scrivi(x.first, x.second)) b->bad("OCL");
}
uint32_t bench_register(Bench *b, int f, uint32_t offset) { return b->access(f, offset); }
void bench_poke(Bench *b, int f, uint32_t offset, uint32_t v) { if (pf_scegli(f) || pf_ocl_scrivi(offset, v)) b->bad("OCL"); }
int bench_fill(Bench *b, int64_t limit) { return b->fill(limit); }
// the same as soon as the next run has started, before the host looks at anything; the program sees a register that cannot be written, and stops
void bench_fill_at_start(Bench *b, int64_t limit) { b->fill_at_start = limit; b->filled = -1; }
int bench_filled(Bench *b) { return b->filled; }                    // -1: it has not happened
// the program dies: the kernel closes its files, nobody turns off anything
void bench_die(Bench *b, fnx_cl *cl) {
    b->files = 0;
    auto *m = (xs_machine *)(void *)cl;                             // the first member
    close(m->lock_fd);
    for (int fd : m->ring_fd) if (fd >= 0) close(fd);
    memset(m, 0xA5, sizeof *m);
    free(cl);
}
}
