// Recorded outputs of the chip: writes them (pk_record.sv) and gives them back (gen_replay.py). Only svdpi.h and the C library.
//   +PATCH=FILE   lines "cycle bit width value": from the outputs of that cycle on this field is replaced, for that cycle only
//   +INLOG=FILE   the inputs of every cycle, as the bench drove them: two benches answered alike if these files are the same
// The first line of a recording is its header: magic, output words, input words.
#include "svdpi.h"
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <fcntl.h>
#include <map>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

static FILE *rec = nullptr, *inlog = nullptr;
static uint32_t head[4] = {0x504b5231, 0, 0, 0};
static const uint32_t *rows = nullptr;
static size_t count = 0, k = 0, width = 0, wrong = 0, first_wrong = 0;
struct Patch { int bit, width; uint64_t value; };
static std::map<size_t, std::vector<Patch>> patches;

extern "C" {
long long rp_clock() {
    timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec * 1000000000LL + t.tv_nsec;
}
int rp_record_open(const char *file, int out_bits, int in_bits) {
    rec = fopen(file, "wb");
    if (!rec) { fprintf(stderr, "cannot write %s\n", file); exit(1); }
    head[1] = (out_bits + 31) / 32; head[2] = (in_bits + 31) / 32;
    fwrite(head, 4, 4, rec);
    return 1;
}
void rp_record(const svBitVecVal *o, const svBitVecVal *i) { fwrite(o, 4, head[1], rec); fwrite(i, 4, head[2], rec); }
void rp_record_close() { if (fclose(rec)) { fprintf(stderr, "recording not written\n"); exit(1); } }

int rp_open(const char *file, const char *patch, const char *in, int out_bits, int in_bits) {
    int f = open(file, O_RDONLY);
    struct stat s;
    if (f < 0 || fstat(f, &s)) { fprintf(stderr, "cannot read %s\n", file); exit(1); }
    void *m = mmap(nullptr, s.st_size, PROT_READ, MAP_PRIVATE | MAP_POPULATE, f, 0);
    if (m == MAP_FAILED) { fprintf(stderr, "cannot map %s\n", file); exit(1); }
    memcpy(head, m, 16);
    if (head[0] != 0x504b5231 || head[1] != (uint32_t)(out_bits + 31) / 32 || head[2] != (uint32_t)(in_bits + 31) / 32) { fprintf(stderr, "%s: another chip\n", file); exit(1); }
    rows = (const uint32_t *)m + 4; width = head[1] + head[2]; count = (s.st_size - 16) / 4 / width;
    if (*patch) {
        FILE *p = fopen(patch, "r");
        unsigned long c, v; int b, w;
        if (!p) { fprintf(stderr, "cannot read %s\n", patch); exit(1); }
        while (fscanf(p, "%lu %d %d %lx", &c, &b, &w, &v) == 4) patches[c].push_back({b, w, v});
        fclose(p);
    }
    if (*in) inlog = fopen(in, "wb");
    return (int)count;
}
// Edge k just happened: row k is over (its inputs are compared), row k + 1 goes on the ports. Before the first edge: row 0.
void rp_next(svBit start, const svBitVecVal *in, svBitVecVal *out) {
    if (!start) {
        if (k < count) {
            if (memcmp(rows + k * width + head[1], in, 4 * head[2]) && !wrong++) first_wrong = k;
            if (inlog) fwrite(in, 4, head[2], inlog);
        }
        k++;
    }
    const uint32_t *r = rows + (k < count ? k : count - 1) * width;
    memcpy(out, r, 4 * head[1]);
    if (!patches.empty()) {
        auto p = patches.find(k);
        if (p != patches.end())
            for (const Patch &x : p->second)
                for (int i = 0; i < x.width; i++) {
                    int b = x.bit + i;
                    out[b / 32] = (out[b / 32] & ~(1u << b % 32)) | (uint32_t)(x.value >> i & 1) << b % 32;
                }
    }
}
void rp_close(svBit checked) {
    if (inlog) fclose(inlog);
    if (checked) printf("REPLAY rows %zu edges %zu cycles with other inputs %zu, first %zu\n", count, k, wrong, first_wrong);
    else printf("REPLAY rows %zu edges %zu inputs not driven\n", count, k);
}
}
