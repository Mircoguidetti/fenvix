"""The benches of scambio-pcim, copied and changed in a few places. The original files are never written: each change names a text that must be
there exactly once, so a change over there that matters here stops the build instead of passing unseen."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
LAB = os.path.normpath(os.path.join(ROOT, '..'))
EXCHANGE = os.path.join(LAB, 'scambio-pcim')

# ---- the exchange bench, through exchange_shell
BENCH = [
    ('#include "Vfnxs_exchange.h"\n', '#include "Vbench_top.h"\n#include "ocl_driver.h"\n'),
    ('using Module = Vfnxs_exchange;', 'using Module = Vbench_top;'),
    ('x[f]->rst = 1; x[f]->rx_pronto = 1; }', 'x[f]->rst = 1; x[f]->rx_pronto = 1; ocl_quiet(*x[f]); }'),
    ('''    x[f]->c_req = 1; x[f]->c_we = we; x[f]->c_addr = r; x[f]->c_wd = v;
    step(); x[f]->c_req = 0;
    return x[f]->c_rd;
''', '    return ocl_access(*x[f], 0x200 + 4 * r, we, v, [&] { step(); });\n'),
    # the status is seen on every cycle by a probe: the register port now belongs to the OCL
    ('      if (!v->c_req) { v->c_req = 1; v->c_we = 0; v->c_addr = FNXS_R_STATUS; watch[f] = true; }', '      watch[f] = true;'),
    ('was_read ? v->c_rd : 0', 'was_read ? v->probe : 0'),
    ('      if (watch[f]) { watch[f] = false; v->c_req = 0; }\n',
     '      if (v->fixed_bad) bad("a signal tied to 0 moves");\n'),
]
MEMORY = [
    # "nothing to send" (register 3, bit 2) counts the write addresses handed to the slice, not those the shell can see
    ('uint64_t aw_given[3]{}', 'uint64_t internal = 0, aw_given[3]{}'),
    ('q.aw_given[0] = q.aw_tot + (x->m_awvalid && !x->m_awready);',
     'q.internal += x->i_awvalid && x->i_awready; q.aw_given[0] = q.internal + (x->i_awvalid && !x->i_awready);'),
]
# case 25 reads a counter twice, 5,000 cycles apart; a read through the OCL takes READ_CYCLES (measured by the bench itself) instead of 1
DIRECT = [
    ('uint32_t p = k.reg(0, 23, false, 0); for (int i = 0; i < 5000; i++) k.step();',
     'uint64_t c0 = k.mem.cycle; uint32_t p = k.reg(0, 23, false, 0); int read = (int)(k.mem.cycle - c0); for (int i = 0; i < 5000; i++) k.step();'),
    ('k.expect(d >= 5000 && d <= 5002,', 'k.expect(read <= 6 && d >= 5000 + read - 1 && d <= 5002 + read - 1,'),
]

# ---- the real v4 cores: HR = 1 (the host port answers 6 cycles later). Used with and without exchange_shell
CORES_HR = [
    ('x[f]->rst = x[f]->rst_core = 1; }', 'x[f]->rst = x[f]->rst_core = 1; x[f]->h_req = x[f]->h_we = 0; }'),
    ('alone(f); v.h_req = v.h_we = 0;\n', 'alone(f); v.h_req = v.h_we = 0; for (int i = 0; i < 8 && !v.h_ack; i++) alone(f);\n'),
    ('alone(f); v.h_req = 0;\n', 'alone(f); v.h_req = 0; for (int i = 0; i < 8 && !v.h_ack; i++) alone(f);\n'),
    # the start takes a few cycles to reach the machine: until then `o_stato` still tells of the run before
    ('  std::vector<int64_t> start_at;\n', '  std::vector<int64_t> start_at; uint64_t last_start = 0;\n'),
    ('v.h_wd = run_n; start_at[f] = -1; }', 'v.h_wd = run_n; start_at[f] = -1; last_start = mem.cycle; }'),
    ('      bool ok = true;\n', '      bool ok = mem.cycle > last_start + 8;\n'),
]
CORES_TOP_HR = [
    ('parameter int DT = 1,\n', 'parameter int DT = 1, parameter int HR = 0,\n'),
    ('.DT(DT), ', '.DT(DT), .HR(HR), '),
]
# ---- and with exchange_shell and the real host program
CORES_SHELL = [
    ('#include "Vreal_cores_top.h"\n', '#include "Vcores_top.h"\nusing Vreal_cores_top = Vcores_top;\n#include "exchange_platform.h"\n#include "ocl_driver.h"\n#include <sys/stat.h>\n#include <unistd.h>\n'),
    ('fnxs_host h{};\n', 'xs_machine xm{}; fnxs_host &h = xm.host;\n  static thread_local RealCores *now; std::string dir; xs_config config{};\n'),
    ('mem(9 * ((size_t)2048 << a) + 4096,', 'mem((size_t)9 * XS_PAGE,'),
    ('''    mem.t = t; h.n = h.all = F; h.a = a;
    for (int i = 0; i < 9; i++) { uint64_t off = (uint64_t)i * ((uint64_t)2048 << a); h.virt[i] = &mem.m[off]; h.phys[i] = mem.base + off; }
''', '    now = this; mem.t = t;\n'),
    ('''    h.p.ctx = this;
    h.p.read = [](void *q, int f, unsigned r) { return ((RealCores *)q)->reg(f, r, false, 0); };
    h.p.write = [](void *q, int f, unsigned r, uint32_t v) { ((RealCores *)q)->reg(f, r, true, v); };
    h.p.wait_us = [](void *q, unsigned us) { for (unsigned i = 0; i < us * 4; i++) ((RealCores *)q)->step(); };
''', ''),
    ('x[f]->h_req = x[f]->h_we = 0; }', 'x[f]->h_req = x[f]->h_we = 0; ocl_quiet(*x[f]); }'),
    ('''    for (auto &v : x) v->rst = v->rst_core = 0;
    step();
  }
  ~RealCores() { for (auto &v : x) v->final(); }
''', '''    for (auto &v : x) v->rst = v->rst_core = 0;
    step();
    char name[] = "/tmp/cores-XXXXXX"; if (!mkdtemp(name)) bad("mkdtemp");
    dir = name;
    for (int f = 0; f < F; f++) power_cycle(f);
    config.fpgas = config.machine_fpgas = F; config.a = a;
    open_host();
  }
  ~RealCores() { for (auto &v : x) v->final(); if (!dir.empty() && system(("rm -rf " + dir).c_str())) perror("rm"); }

  std::string device(int f) const { char s[40]; snprintf(s, sizeof s, "/0000:%02x:00.0", 0x34 + f); return dir + s; }
  void power_cycle(int f) {                // the PCI side of a loaded AFI: memory and bus master bits off
    mkdir(device(f).c_str(), 0700); uint8_t c[64] = {0};
    FILE *o = fopen((device(f) + "/config").c_str(), "w"); if (!o || fwrite(c, 1, 64, o) != 64 || fclose(o)) bad("config");
  }
  void open_host() {
    std::string lock = dir + "/lock"; config.ring_dir = config.pci_dir = dir.c_str(); config.lock_path = lock.c_str();
    if (xs_open(&xm, &config)) bad(std::string("xs_open: ") + xm.error);
    if (h.a != config.a || h.n != F) bad("xs_open: wrong shape");
  }
  void crash() { close(xm.lock_fd); for (int fd : xm.ring_fd) if (fd >= 0) close(fd); memset(&xm, 0xA5, sizeof xm); }          // the kernel closes, nobody turns off
  uint32_t ocl(int f, uint32_t address, bool write, uint32_t v) { return ocl_access(*x[f], address, write, v, [&] { step(); }); }
'''),
    ('''    x[f]->c_req = 1; x[f]->c_we = we; x[f]->c_addr = r; x[f]->c_wd = v; step(); x[f]->c_req = 0; return x[f]->c_rd;
''', '    return ocl(f, XS_REGISTERS + 4 * r, we, v);\n'),
    ('  void turn_on() { mem.layout', '''  void turn_on() {
    for (int f = 0; f < F; f++) { FILE *i = fopen((device(f) + "/config").c_str(), "r"); uint8_t c[8]; if (!i || fread(c, 1, 8, i) != 8 || fclose(i) || (c[4] & 6) != 6) bad("bus master off"); }
    mem.layout'''),
    ('int attempt(void *b, G g) { try { g(*(RealCores *)b);', 'int attempt(void *b, G g) { RealCores::now = (RealCores *)b; try { g(*(RealCores *)b);'),
    ('thread_local std::string err;\n', 'thread_local std::string err;\nthread_local RealCores *RealCores::now;\n'),
    ('''    fnxs_host z = x.h; memset(&x.h, 0, sizeof x.h); x.h.p = z.p; x.h.n = z.n; x.h.all = z.all; x.h.a = z.a; memcpy(x.h.virt, z.virt, sizeof z.virt); memcpy(x.h.phys, z.phys, sizeof z.phys);
''', ''),
    ('    x.turn_off(); if (!no_rst) x.rst(afi != 0); x.turn_on();\n', '''    x.crash(); x.open_host(); x.mem.on = false;
    for (int f = 0; f < x.F; f++) if (!x.mem.is_empty(f)) x.bad("stopped with something in flight");
    if (!no_rst) x.rst(afi != 0);
    if (!no_rst && afi) {                  // the AFI was loaded again: close and open, as the contract of xs_open says
      if (xs_close(&x.xm)) x.bad("xs_close");
      for (int f = 0; f < x.F; f++) x.power_cycle(f);
      x.open_host();
    }
    x.turn_on();
'''),
    ('uint64_t v_count(void *b, int i) { auto &x = *(RealCores *)b; return i == 0 ? x.c_cycles : i == 1 ? x.c_lots : x.c_rereads; }\n}\n',
     'uint64_t v_count(void *b, int i) { auto &x = *(RealCores *)b; return i == 0 ? x.c_cycles : i == 1 ? x.c_lots : x.c_rereads; }\n}\n#include "cores_sdk.h"\n'),
]


def patched(path, changes):
    text = open(path, encoding='utf-8').read()
    for old, new in changes:
        if text.count(old) != 1:
            raise SystemExit(f'{path}: this text is there {text.count(old)} times, not once:\n{old}')
        text = text.replace(old, new)
    return text


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if not os.path.exists(path) or open(path, encoding='utf-8').read() != text:
        with open(path, 'w', encoding='utf-8') as f:
            f.write(text)


def exchange_bench(to):
    """bench.cpp and its headers, with the same folders as over there"""
    b = os.path.join(EXCHANGE, 'bench')
    write(os.path.join(to, 'bench', 'bench.cpp'), patched(os.path.join(b, 'bench.cpp'), BENCH))
    write(os.path.join(to, 'bench', 'memory.h'), patched(os.path.join(b, 'memory.h'), MEMORY))
    write(os.path.join(to, 'bench', 'direct.h'), patched(os.path.join(b, 'direct.h'), DIRECT))
    write(os.path.join(to, 'bench', 'duration.h'), patched(os.path.join(b, 'duration.h'), []))
    write(os.path.join(to, 'host', 'fnxs_host.h'), patched(os.path.join(EXCHANGE, 'host', 'fnxs_host.h'), []))


def cores_bench(to, shell):
    b = os.path.join(EXCHANGE, 'bench')
    write(os.path.join(to, 'bench', 'real_cores.cpp'), patched(os.path.join(b, 'real_cores.cpp'), CORES_HR + (CORES_SHELL if shell else [])))
    write(os.path.join(to, 'bench', 'memory.h'), patched(os.path.join(b, 'memory.h'), []))
    write(os.path.join(to, 'host', 'fnxs_host.h'), patched(os.path.join(EXCHANGE, 'host', 'fnxs_host.h'), []))
    if not shell:
        write(os.path.join(to, 'bench', 'real_cores_top.sv'), patched(os.path.join(b, 'real_cores_top.sv'), CORES_TOP_HR))
