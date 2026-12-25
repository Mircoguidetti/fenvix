// See shadow.h. Built by shadow.sh with Verilator, every name visible, all state 0 at the start. TOP: the class of Verilator.
#include "shadow.h"
#include "verilated.h"
#include "verilated_syms.h"
#include TOP_H
#include <map>
#include <regex>

namespace {
struct Mine : Shadow {
    VerilatedContext context;
    TOP *top;
    std::string root;
    Mine() {
        top = new TOP{&context};
        top->clock = 0;
        top->eval();
        root = std::string("TOP.") + TOP_NAME;
    }
    ~Mine() override { top->final(); delete top; }
    const VerilatedVar *var(const std::string &scope, const std::string &name) {
        const VerilatedScope *s = context.scopeFind(scope.c_str());
        return s ? s->varFind(name.c_str()) : nullptr;
    }
    Seen find(const std::string &name) override {
        std::string path = root;
        size_t a = 0;
        for (size_t b; (b = name.find('/', a)) != std::string::npos; a = b + 1) path += "." + name.substr(a, b - a);
        std::string last = name.substr(a);
        static const std::regex block(R"((\w+)_(\d+)\.(\w+))");       // a register of a generate block
        std::smatch m;
        if (std::regex_match(last, m, block)) { path += "." + m[1].str() + "[" + m[2].str() + "]"; last = m[3].str(); }
        const VerilatedVar *v = var(path, last);
        Seen r;
        if (!v || v->udims() > 1) return r;
        r.data = (uint8_t *)v->datap(); r.bits = (int)v->entBits(); r.bytes = (int)v->entSize();
        if (v->udims()) { r.depth = v->elements(1); r.rising = v->left(1) <= v->right(1); }
        return r;
    }
    const VerilatedVar *port(const std::string &n) { return var("TOP.TOP", n); }
    bool set(const std::string &n, uint64_t x) override {
        const VerilatedVar *v = port(n);
        if (!v || v->entSize() > 8) return false;
        memcpy(v->datap(), &x, v->entSize());
        return true;
    }
    std::vector<uint32_t> get(const std::string &n) override {
        const VerilatedVar *v = port(n);
        if (!v) return {};
        std::vector<uint32_t> r((v->entBits() + 31) / 32, 0);
        memcpy(r.data(), v->datap(), std::min((size_t)v->entSize(), 4 * r.size()));
        return r;
    }
    void settle() override { top->clock = 0; top->eval(); }
    void edge() override { top->clock = 1; top->eval(); top->clock = 0; top->eval(); }
};
}  // namespace
extern "C" Shadow *shadow_new() { return new Mine; }
