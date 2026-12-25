// The machine with one FPGA, simulated: the whole CL as the synthesis builds it (fnx_cl_f2, with the clock crossing and two clocks) in Verilator, under host/run.c,
// board.c, aws.c, mixed_platform.c and exchange_platform.c as they are. Linked with them it makes small_run_sim, which is small_run on this machine.
// The program sees only what AWS gives: BAR0, the DMA (through the fake shell of phase 3, fase3/banco/piattaforma_cl.cpp) and the memory of the rings, with the
// referee of the bus (scambio-pcim/bench/memory.h). One cycle of the shell is 4 ns for the circuit and 250 ns for the program, so that waits are short.
//
// SMALL_BENCH_ROOT: the folder given to --root. SMALL_BENCH_SEED. SMALL_BENCH: what goes wrong, "name=value,name=value":
//   lose_poke=OFFSET:N      the Nth write of that register is lost; from then on, all of them, with N negative
//   lose_dma=N, half_dma=N  of the Nth DMA to the card nothing arrives, or all but its first word
//   shift_dma=ADDRESS       the DMA that writes this word of the host port (hex) puts it in the place after: only once
//   lose_word=ADDRESS       the same, but the word is not written
//   flip_word=ADDRESS       the same, but it arrives with its lowest bit changed
//   mem_wire=BIT            that wire of the address of the memories is always 0
//   ones_peek=N             the Nth read of BAR0 gives all ones, once
//   dead=N                  from the Nth start of the machine, some cycles later, the FPGA is not there any more: writes vanish, reads are all ones
//   clock=N                 the same, but it is the clock of the cores that is lost
//   clock_dma=N             the clock is lost in the middle of the Nth DMA from the card
//   error=N                 the same as dead=N, but half a word arrives by the DMA: error bit in 0x08
//   stuck=N                 the same, but the shell takes no more writes of the exchange
//   pause=N:CYCLES          the program stands still for so many cycles, in the Nth start's round
//   identity=V, version=V   what the CL says it is
//   no_driver=1             there is no /dev/xdma
//   no_dma_look=1           (not a fault) no complaint when 0x34 is not the first thing read after a DMA
// A file `reload` in the folder: at the next fpga_mgmt_init the AFI is loaded again, and what was broken is good (it is what --reload does in the tests).
// At the end of the program: a line BENCH|, with what the circuit says and how many writes have left it after that.
#include "Vfnx_cl.h"
#include "verilated.h"
#include "../host/from-host-v4/fnx_v4_map.h"
#include "../../exchange-shell/host/exchange_platform.h"
#include "memory.h"
#include "piattaforma.h"
#include "piattaforma_cl.h"
#include <cerrno>
#include <cstdarg>
#include <fpga_dma_mem.h>
#include <fpga_mgmt.h>
#include <fpga_pci.h>
#include <linux/magic.h>
#include <memory>
#include <sys/stat.h>
#include <sys/vfs.h>
#include <unistd.h>

double sc_time_stamp() { return 0; }

namespace {
constexpr int NS = 250, TO_CARD = 100000, FROM_CARD = 100001;
constexpr uint32_t CLOCK = 0x34, EXCHANGE = V4_CL_EXCHANGE, START = V4_CL_DIRECT + 4 * V4_R_START;

struct Bench {
    Rng rng;
    Memory mem;
    std::unique_ptr<Vfnx_cl> x{new Vfnx_cl};
    Vfnx_cl *pointer = x.get();
    std::string dir, wrong;
    std::map<std::string, std::string> fault;
    // the second clock, in ps
    uint64_t shell = 4000, core = 1, stops = 0, locks = 0;
    double period = 1e6 / 210;
    bool runs = true, broken = false;
    uint64_t bus_from = 0, writes = 0, held = 0;
    int real = 0, n = 0;
    uint16_t session = 0;
    long pokes = 0, written = 0, peeks = 0, to_card = 0, from_card = 0, starts = 0;
    int soon = -1;                                                  // cycles until the trouble of this round
    bool dead = false, look_at_clock = false, answered_ones = false;

    static uint64_t seed() { const char *s = getenv("SMALL_BENCH_SEED"); return s ? strtoull(s, nullptr, 0) : 1; }
    Bench() : rng(seed()), mem((size_t)9 * XS_PAGE, 0x4000000000ull, rng) {
        const char *root = getenv("SMALL_BENCH_ROOT"), *f = getenv("SMALL_BENCH");
        dir = root ? root : ".";
        for (std::string all = f ? f : "", one; !all.empty();) {
            const size_t c = all.find(',');
            one = all.substr(0, c);
            all = c == std::string::npos ? "" : all.substr(c + 1);
            fault[one.substr(0, one.find('='))] = one.substr(one.find('=') + 1);
        }
        mem.t.lr0 = 20; mem.t.lr1 = 400; mem.t.v1 = 200; mem.t.in_order = true; mem.t.pieces = true;
        for (auto &b : mem.m) b = (uint8_t)rng.g();
        mem.zone_of.assign(9, ~0ull);                               // no ring yet: a write goes nowhere
        core = 1 + rng(6000);
        x->clk = x->clk_core = 0;
        x->locked = 1;
        x->eval();
        load_afi();
        connect();
    }
    void connect() {
        finta_collega(1, &pointer, [](void *q, int) { ((Bench *)q)->step(); }, this);
        finta_opzioni(seed(), 0);
    }
    void bad(const std::string &s) {
        if (!wrong.empty()) return;
        wrong = "cycle " + std::to_string(mem.cycle) + ": " + s;
        printf("BENCH|WRONG|%s\n", wrong.c_str());
        fflush(stdout);
    }
    bool has(const char *name) const { return fault.count(name) != 0; }
    long number(const char *name, long none = 0) const { auto i = fault.find(name); return i == fault.end() ? none : strtol(i->second.c_str(), nullptr, 0); }
    long second(const char *name) const { auto i = fault.find(name); const size_t c = i->second.find(':'); return c == std::string::npos ? 0 : strtol(i->second.c_str() + c + 1, nullptr, 0); }

    // ---- the circuit
    void load_afi() {
        auto &v = *x;
        dead = broken = false;
        mem.aw_shut = mem.w_shut = false;
        v.rst_n = 0;
        v.ocl_awvalid = v.ocl_wvalid = v.ocl_bready = v.ocl_arvalid = v.ocl_rready = 0;
        v.pcis_awvalid = v.pcis_wvalid = v.pcis_bready = v.pcis_arvalid = v.pcis_rready = 0;
        bus_from = ~0ull;
        for (int i = 0; i < 6; i++) step();
        v.rst_n = 1;
        mem.on = false;
        for (auto &p : mem.p) p = Memory::Port();
        bus_from = mem.cycle + 1;
        for (int i = 0; i < 4; i++) step();
        const uint8_t c[64] = {0};                                  // memory and bus master off in the PCI configuration
        mkdir((dir + "/0000:34:00.0").c_str(), 0700);
        FILE *o = fopen((dir + "/0000:34:00.0/config").c_str(), "w");
        if (!o || fwrite(c, 1, 64, o) != 64 || fclose(o)) bad("config");
    }
    bool bus_master() const {
        uint8_t c[8] = {0};
        FILE *i = fopen((dir + "/0000:34:00.0/config").c_str(), "r");
        if (!i) return false;
        const bool good = fread(c, 1, 8, i) == 8 && (c[4] & 6) == 6;
        fclose(i);
        return good;
    }
    // as cl-v4-clock/bench/clock_cores.py: an MMCM in reset has no `locked`, and sooner or later no clock; 300 cycles after it, it is good again
    void cores() {
        auto &v = *x;
        if (v.mmcm_rst) { if (v.locked) stops = shell; v.locked = 0; if (!broken) locks = shell + 300 * 4000; else locks = ~0ull; }
        else if (!v.locked && !broken && shell > locks) { v.locked = 1; stops = 0; if (!runs) runs = true, core = shell - 3999; }
        if (stops && shell > stops) runs = false;
        for (; runs && core <= shell; core += (uint64_t)(period * (0.99 + 0.0002 * (double)rng(101)))) {
            v.contextp()->time(core);
            v.clk_core = 1; v.eval();
            v.clk_core = 0; v.eval();
        }
        v.contextp()->time(shell);
        shell += 4000;
    }
    void lose_clock() { broken = true; x->locked = 0; stops = shell + 1 + rng(400000); }
    void step() {
        auto &v = *x;
        mem.advance();
        if (mem.on) for (int p = 0; p < 9; p++) if ((p < n && p != real) || p == 8) {        // the referee must know what the fakes and the host have read
            uint64_t b;
            memcpy(&b, &mem.m[page_of(real) + fnxs_bell_offset(mem.a) + 8 * (size_t)(p == 8 ? real : p)], 8);
            if (b >> 48 == session) mem.rings[real][p].head = (uint32_t)(b >> 24) & 0xFFFFFF;
        }
        if (soon > 0 && !--soon) {
            if (has("dead")) dead = true;
            if (has("clock")) lose_clock();
            if (has("stuck")) mem.aw_shut = mem.w_shut = true;
        }
        cores();
        v.clk = 0;
        mem.drive(real, &v);
        v.eval();
        if (mem.cycle > bus_from) {
            mem.sample(real, &v);
            writes += v.m_awvalid && v.m_awready;
            held += v.held;
            if (v.fixed_bad) bad("a signal tied to 0 moves");
        }
        v.clk = 1;
        v.eval();
        if (mem.errors) bad("bus: " + mem.first_error);
        if (v.contextp()->gotError()) bad("an $error of the circuit or of the MMCM");
    }
    uint32_t access(uint32_t offset) {
        uint32_t v = 0;
        if (pf_scegli(0) || pf_ocl_leggi(offset, &v)) bad(std::string("OCL: ") + finta_errore());
        return v;
    }
    // the page of a participant: that of the real one is ring-0, the first; fake-1, fake-2... are those of the others, in order
    size_t page_of(int p) const { return (size_t)(p == 8 ? 8 : p == real ? 0 : p < real ? p + 1 : p) * XS_PAGE; }

    // ---- what the program does
    int peek(uint32_t offset, uint32_t *v) {
        *v = 0;
        if (!wrong.empty()) return 1;
        if (look_at_clock && offset != CLOCK && !dead && !has("no_dma_look")) bad("after a DMA the first thing looked at is not 0x34");
        look_at_clock = false;
        if (dead || ++peeks == number("ones_peek")) return *v = UINT32_MAX, 0;
        *v = access(offset);
        if (offset == V4_CL_ID && has("identity")) *v = (uint32_t)number("identity");
        if (offset == V4_CL_VERSION && has("version")) *v = (uint32_t)number("version");
        if (offset == EXCHANGE + 4 * FNXS_R_STATUS && (*v & ~(uint32_t)FNXS_IDLE) == FNXS_STOPPED) {
            if (!mem.is_empty(real)) bad("it says that it has stopped, with something outstanding");
            mem.on = false;
        }
        return !wrong.empty();
    }
    void turned_on() {
        auto reg = [&](unsigned r) { return access(EXCHANGE + 4 * r); };
        auto at = [&](unsigned r, uint64_t want) { if ((reg(r) | (uint64_t)reg(r + 1) << 32) != want) bad("turned on with an address that is not right in register " + std::to_string(r)); };
        const uint32_t number_reg = reg(FNXS_R_NUMBER);
        const int a = (int)(number_reg >> 8 & 0xFF);
        real = (int)(number_reg & 7);
        session = (uint16_t)reg(FNXS_R_SESSION);
        n = real + 1;
        for (int p = 0; p < 8; p++) if (p != real && reg(FNXS_R_PARTICIPANT + 8 * (unsigned)p + 6) & 1) n = std::max(n, p + 1);
        if (!bus_master()) bad("bus master off");
        if (reg(0) == 0) bad("no exchange");
        uint64_t phys[9];
        for (int p = 0; p < 9; p++) phys[p] = mem.base + (p < n || p == 8 ? page_of(p) : (size_t)p * XS_PAGE);
        const uint64_t bells = fnxs_bell_offset(a);
        at(FNXS_R_BELL, phys[real] + bells);
        for (int p = 0; p < 9; p++) if ((p < n && p != real) || p == 8) {
            const unsigned r = FNXS_R_PARTICIPANT + 8 * (unsigned)p;
            at(r, phys[p] + fnxs_ring_offset(a, fnxs_place(real, p)));
            at(r + 2, phys[real] + fnxs_ring_offset(a, fnxs_place(p, real)));
            at(r + 4, phys[p] + bells);
        }
        mem.layout(n, a, 0, phys);
        mem.on = true;
    }
    int poke(uint32_t offset, uint32_t v) {
        if (!wrong.empty()) return 1;
        written++;
        if (dead) return 0;
        if (has("lose_poke") && offset == (uint32_t)number("lose_poke")) {
            const long which = second("lose_poke");
            if (++pokes == which || (which < 0 && pokes >= -which)) return 0;
        }
        if (offset == EXCHANGE + 4 * FNXS_R_COMMAND && (v & 1)) turned_on();
        if (pf_scegli(0) || pf_ocl_scrivi(offset, v)) bad(std::string("OCL: ") + finta_errore());
        if (offset == START) {
            starts++;
            for (const char *k : {"dead", "clock", "stuck"}) if (starts == number(k)) soon = 40 + (int)rng(200);
            if (starts == number("error")) { uint32_t w = 5; if (pf_bar4_scrivi(8, &w, 4)) bad(std::string("PCIS: ") + finta_errore()); }
        }
        return !wrong.empty();
    }
    ssize_t dma(int file, void *data, size_t bytes, uint64_t address) {
        const bool reads = file == FROM_CARD;
        if (file != TO_CARD && file != FROM_CARD) { bad("a DMA on another file"); return -1; }
        if (bytes > V4_DMA_MOST || bytes % 8 || address % 8 || address >> 21 != (address + bytes - 1) >> 21) bad("a DMA too long, or over two spaces");
        if (!wrong.empty()) return errno = EIO, -1;
        look_at_clock = true;
        if (dead) return reads ? memset(data, 0xFF, bytes) : data, (ssize_t)bytes;
        const long count = reads ? ++from_card : ++to_card;
        if (reads && count == number("clock_dma")) lose_clock();
        if (broken) for (int i = 0; i < 200; i++) step();
        if (!reads && count == number("lose_dma")) return (ssize_t)bytes;
        std::vector<uint64_t> w((uint64_t *)data, (uint64_t *)data + bytes / 8);
        size_t from = !reads && count == number("half_dma") ? 1 : 0;
        for (const char *k : {"shift_dma", "lose_word", "flip_word"}) {
            const uint64_t place = has(k) ? strtoull(fault[k].c_str(), nullptr, 16) : 0;
            if (reads || !has(k) || place < address / 8 || place >= address / 8 + w.size()) continue;
            const size_t i = place - address / 8;
            uint64_t v = w[i];
            fault.erase(k);
            if (!strcmp(k, "flip_word")) { w[i] ^= 1; break; }
            // the words before it, that one in its place, or nowhere, and those after it
            if (i && pf_dma(0, w.data(), 8 * i, address)) bad("DMA");
            if (i + 1 < w.size() && pf_dma(0, &w[i + 1], 8 * (w.size() - i - 1), address + 8 * (i + 1))) bad("DMA");
            if (!strcmp(k, "shift_dma") && pf_dma(0, &v, 8, address + 8 * (i + 1))) bad("DMA");
            return (ssize_t)bytes;
        }
        const uint64_t bit = 8ull << number("mem_wire");
        if (has("mem_wire") && (address >> 21 & 3) == 1 && !(address >> 34)) {              // the memory of a core. A wire from 10 on is the same for a whole DMA of 1,024 words that begins at one of its multiples
            if (address % V4_DMA_MOST || bit < V4_DMA_MOST) bad("mem_wire: not for this DMA");
            if (pf_dma(reads, w.data(), bytes, address & ~bit)) bad("DMA");
        } else if (pf_scegli(0) || pf_dma(reads, w.data() + from, bytes - 8 * from, address + 8 * from)) {
            if (x->locked) bad(std::string("DMA: ") + finta_errore());
            else {                                                  // SLVERR: the shell does not tell the host. It gives up at the first beat: the others must come
                auto &v = *x;
                v.pcis_awvalid = v.pcis_wvalid = v.pcis_arvalid = 0;
                v.pcis_bready = v.pcis_rready = 1;
                for (int i = 0; i < 3000; i++) step();
                connect();
                for (auto &d : w) d = 0;
            }
        }
        if (reads) memcpy(data, w.data(), bytes);
        return wrong.empty() ? (ssize_t)bytes : -1;
    }
    void pause() {
        for (uint64_t i = 1 + rng(40); i; i--) step();
        if (has("pause") && starts == number("pause")) {
            const long cycles = second("pause");
            fault.erase("pause");
            for (long i = 0; i < cycles; i++) step();
        }
    }
    void end() {
        const uint32_t status = access(EXCHANGE + 4 * FNXS_R_STATUS);
        printf("BENCH|asked|writes %ld, reads %ld, DMA %ld and %ld, cycles %llu\n", written, peeks, to_card, from_card, (unsigned long long)mem.cycle);
        const uint64_t before = writes;
        for (int i = 0; i < 20000; i++) step();
        printf("BENCH|end|exchange %s|%llu writes after it|cycles %llu|clock %#x|held %llu\n", dead || broken ? "not to be asked" : (status & ~(uint32_t)FNXS_IDLE) == FNXS_STOPPED ? "stopped" : "ON",
               (unsigned long long)(writes - before), (unsigned long long)mem.cycle, access(CLOCK), (unsigned long long)held);
        fflush(stdout);
    }
};
Bench *B;
Bench &b() {
    if (!B) { B = new Bench; atexit([] { B->end(); B->x->final(); }); }
    return *B;
}
fpga_pci_resource_map sdk_device(int function) {
    fpga_pci_resource_map d;
    memset(&d, 0, sizeof d);
    d.bus = 0x34;
    d.func = (uint8_t)function;
    return d;
}
}  // namespace

// ------------------------------------------------------------------ the AWS SDK and the system (redirect.h)
extern "C" {
int fpga_mgmt_init(void) {
    const std::string again = b().dir + "/reload";
    if (!access(again.c_str(), F_OK)) { unlink(again.c_str()); b().load_afi(); b().fault.clear(); }
    return 0;
}
int fpga_mgmt_close(void) { return 0; }
int fpga_pci_get_all_slot_specs(struct fpga_slot_spec *spec, int size) { if (size) for (int f = 0; f < 2; f++) spec[0].map[f] = sdk_device(f); return 0; }
int fpga_mgmt_describe_local_image(int, struct fpga_mgmt_image_info *info, uint32_t) { info->status = FPGA_STATUS_LOADED; info->spec.map[FPGA_APP_PF] = sdk_device(0); return 0; }
int fpga_pci_attach(int slot, int, int, uint32_t, pci_bar_handle_t *h) { *h = slot; return 0; }
int fpga_pci_detach(pci_bar_handle_t) { return 0; }
int fpga_pci_peek(pci_bar_handle_t, uint64_t offset, uint32_t *v) { return b().peek((uint32_t)offset, v); }
int fpga_pci_poke(pci_bar_handle_t, uint64_t offset, uint32_t v) { return b().poke((uint32_t)offset, v); }
int fpga_dma_open_queue(int, int, int, bool is_read) { return b().has("no_driver") ? -1 : is_read ? FROM_CARD : TO_CARD; }
int fpga_dma_mem_map(int fd, size_t, uint64_t *va, uint64_t *pa) {
    char link[64], path[600];
    snprintf(link, sizeof link, "/proc/self/fd/%d", fd);
    const ssize_t n = readlink(link, path, sizeof path - 1);
    if (n < 0) return 1;
    path[n] = 0;
    const char *name = strrchr(path, '/') + 1;                      // ring-host, ring-0, fake-1...
    const size_t i = !strcmp(name, "ring-host") ? 8 : (size_t)atoi(name + 5);
    if (i > 8) return 1;
    *va = (uint64_t)(uintptr_t)&b().mem.m[i * XS_PAGE];
    *pa = b().mem.base + i * XS_PAGE;
    memset((void *)(uintptr_t)*va, 0, 4);                           // like the real one
    return 0;
}
int fpga_dma_mem_unmap(uint64_t *va, size_t) { *va = 0; return 0; }
int bench_fstatfs(int, struct statfs *fs) { memset(fs, 0, sizeof *fs); fs->f_type = HUGETLBFS_MAGIC; fs->f_bsize = XS_PAGE; return 0; }
int bench_clock_gettime(clockid_t, struct timespec *t) { const uint64_t n = b().mem.cycle * NS; t->tv_sec = (time_t)(n / 1000000000); t->tv_nsec = (long)(n % 1000000000); return 0; }
int bench_clock_nanosleep(clockid_t, int, const struct timespec *t, struct timespec *) {
    const uint64_t until = (uint64_t)t->tv_sec * 1000000000 + (uint64_t)t->tv_nsec;
    while (b().mem.cycle * NS < until) b().step();
    return 0;
}
ssize_t bench_pread(int fd, void *data, size_t n, off_t address) { return b().dma(fd, data, n, (uint64_t)address); }
ssize_t bench_pwrite(int fd, const void *data, size_t n, off_t address) { return b().dma(fd, (void *)data, n, (uint64_t)address); }
int bench_close(int fd) { return fd >= TO_CARD ? 0 : close(fd); }
void bench_pause(void) { b().pause(); }
}
