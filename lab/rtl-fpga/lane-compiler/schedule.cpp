// List schedule of one FPGA with the lane. It starts from the function `calendario` of `../corsia-lr10/corsia.cpp` and gives the same
// cycles, slots, ports and banks as `../corsia-calendario/registri/calendario_vincolato.py` (proof P1), on any graph given from outside.
// Two rules are new: at most one XSEND per cycle in the lane, and an XSEND of the lane is done after L cycles (the caller gives `tail`).
//
// Rules, cycle by cycle, all cores together; in each core the ready node with the highest priority goes first:
// - a normal core issues one node per cycle; a SEND between normal cores takes the links of the torus, first x then y, and one arrival;
// - the lane issues up to 8. A result goes to the bank of its slot, the emptiest one; an arrival to the emptiest free port;
// - lane reads: for each operand field, one register per bank and cycle;
// - a lane bank holds up to `depth` live registers; a register is free again when its last reader issues.
#include <algorithm>
#include <cstring>
#include <functional>
#include <queue>
#include <tuple>
#include <vector>
using namespace std;

enum { OP, SEND_VALUE, WRITE_STATE, SEND_COPY, XSEND };  // node kinds
enum { CYCLE_LIMIT = -1, STUCK = -2 };                   // no schedule
static const int SLOTS = 8, FIELDS = 4, MAX_CYCLES = 1 << 20;

struct Problem {
    int n, values, NX, NY, L, Lf, Sc, depth;
    const int *kind, *core, *dest, *tail;                // tail: cycles from issue to the end of the effect
    const int *start, *to, *cost;                        // edges: node i has to[start[i]..start[i + 1])
    const int *reads;                                    // n * FIELDS values, -1 = field not used
    const int *writes;                                   // value written by the node (the state word for WRITE_STATE and SEND_COPY), -1 = none
    const int *keeps;                                    // per value: 1 = its lane register is never free again (chip output)
    int fixed;
    const int *fixed_value, *fixed_group;                // lane registers held for the whole Vcycle: 0 = arrival banks, 1 = slot banks
};

struct Result { int *t, *slot, *port, *bank; };

static vector<int> topological_order(const Problem &p) {
    vector<int> missing(p.n, 0), order;
    for (int e = 0; e < p.start[p.n]; e++) missing[p.to[e]]++;
    for (int i = 0; i < p.n; i++) if (!missing[i]) order.push_back(i);
    for (size_t i = 0; i < order.size(); i++)
        for (int e = p.start[order[i]]; e < p.start[order[i] + 1]; e++) if (!--missing[p.to[e]]) order.push_back(p.to[e]);
    return order;
}

// bitmap over cycles that grows when needed
struct Timeline {
    int width;
    vector<unsigned char> used;
    explicit Timeline(int w) : width(w) {}
    unsigned char &at(int cycle, int place) {
        size_t i = (size_t)cycle * width + place;
        if (i >= used.size()) used.resize(max(i + 1, used.size() * 2), 0);
        return used[i];
    }
};

static int run(const Problem &p, const vector<int> &order, const vector<int> &extra, Result out) {
    const int LANE = p.NX * p.NY, n = p.n;
    vector<int> priority(n), ready_at(n, 0), missing(n, 0);
    for (int i = n - 1; i >= 0; i--) {
        int z = order[i], v = p.tail[z] + extra[z];
        for (int e = p.start[z]; e < p.start[z + 1]; e++) v = max(v, p.cost[e] + priority[p.to[e]]);
        priority[z] = v;
    }
    for (int e = 0; e < p.start[n]; e++) missing[p.to[e]]++;
    // banks 0..7 take the arrivals, 8..15 the results of the slots
    vector<int> live(2 * SLOTS, 0), reads_left(p.values, 0);
    vector<char> held(p.values, 0);
    fill(out.bank, out.bank + p.values, -1);
    for (int i = 0; i < p.fixed; i++) {
        int first = p.fixed_group[i] * SLOTS;
        int b = min_element(live.begin() + first, live.begin() + first + SLOTS) - live.begin();
        out.bank[p.fixed_value[i]] = b;
        held[p.fixed_value[i]] = true;
        live[b]++;
    }
    auto first_mention = [&](const int *r, int f) { return r[f] >= 0 && find(r, r + f, r[f]) == r + f; };
    for (int i = 0; i < n; i++) if (p.core[i] == LANE)
        for (int f = 0; f < FIELDS; f++) if (first_mention(p.reads + i * FIELDS, f)) reads_left[p.reads[i * FIELDS + f]]++;

    typedef tuple<int, int, int> Waiting;                // (ready from cycle, -priority, node)
    typedef pair<int, int> Ready;                        // (-priority, node)
    priority_queue<Waiting, vector<Waiting>, greater<Waiting>> waiting;
    vector<priority_queue<Ready, vector<Ready>, greater<Ready>>> ready(LANE + 1);
    vector<int> busy;                                    // cores with ready nodes, in the order in which they got the first one
    for (int i = 0; i < n; i++) if (!missing[i]) waiting.push({0, -priority[i], i});
    Timeline links(2 * LANE), arrivals(LANE + 1), ports(1);
    fill(out.port, out.port + n, -1);                    // cycle and slot are always written, the port only for what enters the lane
    int taken[2 * SLOTS][FIELDS];                        // value read this cycle in each bank for each field
    vector<Ready> refused;
    vector<int> issued;
    int done = 0, t = 0, idle = 0, end = 1;
    const int longest = max(*max_element(p.tail, p.tail + n), p.start[n] ? *max_element(p.cost, p.cost + p.start[n]) : 0);

    while (done < n) {
        while (!waiting.empty() && get<0>(waiting.top()) <= t) {
            int q = get<1>(waiting.top()), i = get<2>(waiting.top()), c = p.core[i];
            waiting.pop();
            if (ready[c].empty()) busy.push_back(c);
            ready[c].push({q, i});
        }
        if (t > MAX_CYCLES) return CYCLE_LIMIT;
        int before = done;
        size_t kept = 0;
        for (size_t k = 0; k < busy.size(); k++) {
            const int c = busy[k];
            const bool lane = c == LANE;
            auto &heap = ready[c];
            unsigned free_slots = (1u << SLOTS) - 1;
            bool xsend_done = false;
            if (lane) memset(taken, -1, sizeof taken);
            refused.clear(); issued.clear();
            while (!heap.empty() && (int)issued.size() < (lane ? SLOTS : 1)) {
                const Ready top = heap.top();
                heap.pop();
                const int i = top.second, kind = p.kind[i], *r = p.reads + i * FIELDS;
                int slot = -1, port = -1;
                // choices to issue node i now; false when it has to wait
                auto fits = [&]() {
                    if (lane) {
                        for (int f = 0; f < FIELDS; f++) if (r[f] >= 0) {
                            int u = taken[out.bank[r[f]]][f];
                            if (u >= 0 && u != r[f]) return false;
                        }
                        if (kind == XSEND && xsend_done) return false;
                        if (kind == WRITE_STATE) {
                            slot = out.bank[p.writes[i]] - SLOTS;
                            if (!(free_slots >> slot & 1)) return false;
                        } else {
                            for (int s = 0; s < SLOTS; s++) if (free_slots >> s & 1) {
                                if (kind == OP) {
                                    if (live[SLOTS + s] < p.depth && (slot < 0 || live[SLOTS + s] < live[SLOTS + slot])) slot = s;
                                } else if (slot < 0) slot = s;
                            }
                            if (slot < 0) return false;
                        }
                    }
                    if (kind != SEND_VALUE && kind != SEND_COPY) return true;
                    const int d = p.dest[i], arrival = t + p.tail[i] - 1;
                    if (d == LANE) {
                        unsigned char used = ports.at(arrival, 0);
                        if (kind == SEND_COPY) {
                            port = out.bank[p.writes[i]];
                            if (used >> port & 1) return false;
                        } else {
                            for (int j = 0; j < SLOTS; j++)
                                if (!(used >> j & 1) && live[j] < p.depth && (port < 0 || live[j] < live[port])) port = j;
                            if (port < 0) return false;
                        }
                        ports.at(arrival, 0) |= 1u << port;
                        return true;
                    }
                    if (arrivals.at(arrival, d)) return false;
                    if (!lane) for (int pass = 0; pass < 2; pass++) {      // first look at the whole path, then take it
                        int x = c % p.NX, y = c / p.NX, q = t + p.L;
                        while (x != d % p.NX) {
                            unsigned char &link = links.at(q++, 2 * (y * p.NX + x));
                            if (pass) link = 1; else if (link) return false;
                            x = (x + 1) % p.NX;
                        }
                        while (y != d / p.NX) {
                            unsigned char &link = links.at(q++, 2 * (y * p.NX + x) + 1);
                            if (pass) link = 1; else if (link) return false;
                            y = (y + 1) % p.NY;
                        }
                    }
                    arrivals.at(arrival, d) = 1;
                    return true;
                };
                if (!fits()) { refused.push_back(top); continue; }
                if (lane) {
                    out.slot[i] = slot;
                    free_slots &= ~(1u << slot);
                    xsend_done |= kind == XSEND;
                    for (int f = 0; f < FIELDS; f++) if (r[f] >= 0) taken[out.bank[r[f]]][f] = r[f];
                    if (kind == OP) { out.bank[p.writes[i]] = SLOTS + slot; live[SLOTS + slot]++; }
                    for (int f = 0; f < FIELDS; f++)
                        if (first_mention(r, f) && !--reads_left[r[f]] && !p.keeps[r[f]] && !held[r[f]]) live[out.bank[r[f]]]--;
                }
                if (port >= 0) {
                    out.port[i] = port;
                    if (kind == SEND_VALUE) { out.bank[p.writes[i]] = port; live[port]++; }
                }
                issued.push_back(i);
            }
            for (const Ready &x : refused) heap.push(x);
            if (!heap.empty()) busy[kept++] = c;
            for (int i : issued) { out.t[i] = t; done++; end = max(end, t + p.tail[i]); }
            for (int i : issued)
                for (int e = p.start[i]; e < p.start[i + 1]; e++) {
                    int s = p.to[e];
                    ready_at[s] = max(ready_at[s], t + p.cost[e]);
                    if (!--missing[s]) waiting.push({ready_at[s], -priority[s], s});
                }
        }
        busy.resize(kept);
        idle = done > before ? 0 : idle + 1;
        if (idle > longest) return STUCK;                // everything on its way has arrived, so only a full bank can stop a ready node
        if (!busy.empty()) t++;
        else if (!waiting.empty()) t = max(t + 1, get<0>(waiting.top()));
    }
    return end;
}

// The critical chain: from the node that ends last, back through the predecessor that made it ready last.
struct Backward {
    vector<int> start, from, cost;
    explicit Backward(const Problem &p) : start(p.n + 1, 0), from(p.start[p.n]), cost(p.start[p.n]) {
        for (int e = 0; e < p.start[p.n]; e++) start[p.to[e] + 1]++;
        for (int i = 0; i < p.n; i++) start[i + 1] += start[i];
        vector<int> next = start;
        for (int i = 0; i < p.n; i++)
            for (int e = p.start[i]; e < p.start[i + 1]; e++) { from[next[p.to[e]]] = i; cost[next[p.to[e]]++] = p.cost[e]; }
    }
    vector<pair<int, int>> chain(const Problem &p, const int *t) const {      // (node, cycles it waited after it was ready)
        int z = 0;
        for (int i = 1; i < p.n; i++) if (t[i] + p.tail[i] > t[z] + p.tail[z]) z = i;
        vector<pair<int, int>> out;
        while (start[z + 1] > start[z]) {
            int best = start[z];
            for (int e = start[z]; e < start[z + 1]; e++) if (t[from[e]] + cost[e] > t[from[best]] + cost[best]) best = e;
            out.push_back({z, t[z] - t[from[best]] - cost[best]});
            z = from[best];
        }
        out.push_back({z, t[z]});
        return out;
    }
};

// `rounds` + 1 schedules: after each one, the nodes of the critical chain that waited get that much more priority. The best one stays in
// t, slot, port, bank. history[i]: VCPL of schedule i, negative where it stopped. chain, chain_size: critical chain of the best one.
// -> best VCPL, or the reason why not even the first schedule exists; -3: the graph has a loop.
extern "C" int lane_schedule(int n, int values, int NX, int NY, int L, int Lf, int Sc, int depth, const int *kind, const int *core,
                             const int *dest, const int *tail, const int *start, const int *to, const int *cost, const int *reads,
                             const int *writes, const int *keeps, int fixed, const int *fixed_value, const int *fixed_group, int rounds,
                             int *t, int *slot, int *port, int *bank, int *history, int *chain, int *chain_size) {
    Problem p{n, values, NX, NY, L, Lf, Sc, depth, kind, core, dest, tail, start, to, cost, reads, writes, keeps, fixed, fixed_value, fixed_group};
    Result out{t, slot, port, bank};
    vector<int> order = topological_order(p), extra(n, 0), best_extra;
    if ((int)order.size() != n) return -3;
    Backward back(p);
    int best = 0;
    for (int g = 0; g <= rounds; g++) {
        int v = history[g] = run(p, order, extra, out);
        if (v < 0) {
            if (!g) return v;
            break;                                       // the priorities would not change: every other round would stop here too
        }
        if (!g || v < best) { best = v; best_extra = extra; }
        for (auto &x : back.chain(p, t)) extra[x.first] += x.second;
    }
    run(p, order, best_extra, out);
    vector<pair<int, int>> c = back.chain(p, t);
    *chain_size = c.size();
    for (auto &x : c) *chain++ = x.first;
    return best;
}
