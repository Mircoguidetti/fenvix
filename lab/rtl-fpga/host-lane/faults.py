"""Proof 7 of docs/rtl-fpga/host-lane/PIANO.md: the errors that the code of the lane could have, put one at a time in a copy of the sources by
`host-v4/tests/faults.py`: at least one for each check K1-K13 of CORSIA-v4.md §9 and one for each new write. The test named beside it must see it.

Usage: python3 faults.py [--only TEXT…] [--part I N] [--processes 4]"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'host-v4', 'tests'))
import faults  # noqa: E402

CORE = os.path.join('..', '..', 'runtime-host', 'src', 'program.c')
WORDS = [os.path.join(HERE, 'words.py'), '--processes', '1', '--only']
faults.TESTS = {'words': [*WORDS, 'good', 'sizes', 'limits', 'machine', '--programs', '16', '--compiled', '4'],
                'rules': [*WORDS, 'rules', '--programs', '12', '--compiled', '0'],
                'broken': [*WORDS, 'broken', '--programs', '24', '--compiled', '0', '--broken', '500'],
                'runs': [os.path.join(HERE, 'runs5.py'), '--sequences', '40', '--processes', '1', '--one'],
                'cl': [os.path.join(HERE, 'cl_lane.py'), '--sequences', '1', '--first', '1', '--steps', '2', '--processes', '1', '--one']}
faults.FAULTS = [
    # the checks, as many as they are in CORSIA-v4.md §9
    ('K1 Rnd', 'rules', 'check.c', '  MUST(!p->Rnd, "Rnd = %u: with the lane there are no double zones", p->Rnd);\n', ''),
    ('K1 Rd', 'rules', 'check.c', 'MUST(!p->fast || !x->rd,', 'MUST(1,'),
    ('K1 Lf like L', 'rules', 'check.c', 'FIELD("Lf", 2, p->L - 1,', 'FIELD("Lf", 2, p->L,'),
    ('K1 Lf 1', 'rules', 'check.c', 'FIELD("Lf", 2, p->L - 1,', 'FIELD("Lf", 1, p->L - 1,'),
    ('K1 Sc 0', 'rules', 'check.c', 'FIELD("Sc", 1, 255,', 'FIELD("Sc", 0, 255,'),
    ('K1 Sc 256', 'rules', 'check.c', 'FIELD("Sc", 1, 255,', 'FIELD("Sc", 1, 256,'),
    ('K1 Pc 4097', 'rules', 'check.c', 'FIELD("Pc", 0, 4096,', 'FIELD("Pc", 0, 4097,'),
    ('K1 the latency of the machine', 'words', 'image.c', 'FITS(p->Lf == s->LF && p->Sc == s->SC,', 'FITS(p->Sc == s->SC,'),
    ('K1 the crossing of the machine', 'words', 'image.c', 'FITS(p->Lf == s->LF && p->Sc == s->SC,', 'FITS(p->Lf == s->LF,'),
    ('K1 the room of the machine', 'words', 'image.c', 'FITS(!used || p->Pc == s->LPC,', 'FITS(1,'),
    ('K1 the room, also without a lane', 'words', 'image.c', 'FITS(!used || p->Pc == s->LPC,', 'FITS(p->Pc == s->LPC,'),
    ('K1 a machine without the lane', 'words', 'image.c', '    FITS(s->LF, "isa 5: the machine has no lane");\n', '    if (!s->LF) return 0;\n'),
    ('K1 the sizes of the first FPGA only', 'words', 'image.c', '.LF = lane & 0xff,', '.LF = f ? v->size.LF : (uint32_t)(lane & 0xff),'),
    ('K2 bits outside the fields', 'rules', 'isa.c', '  if (word[0] & ~lane_ops[n].used[0] || word[1] & ~lane_ops[n].used[1]) return "bits set outside the fields";\n', ''),
    ('K2 bits outside the fields, the high half', 'rules', 'isa.c', ' || word[1] & ~lane_ops[n].used[1])', ')'),
    ('K2 a constant out of range', 'rules', 'isa.c', 'return ranges(i, lane_range);', 'return 0;'),
    ('K2 a code that is not there', 'rules', 'isa.c', 'if (n == all) return "there is no such instruction in the lane";', 'if (n == all) n = 0;'),
    ('K3 more words than Pc', 'rules', 'check.c', 'MUST(x->slot[s].n <= p->Pc,', 'MUST(1,'),
    ('K3 a slot longer than the period', 'rules', 'check.c', 'MUST(t <= p->vcpl, "lane of', 'MUST(1, "lane of'),
    ('K4 the bank of a slot', 'rules', 'check.c', 'rd / V4_LANE_BANK == V4_LANE_PORTS + slot', 'rd / V4_LANE_BANK >= V4_LANE_PORTS'),
    ('K5 two registers of a bank', 'rules', 'flight.c', 'a[i - 1].where != a[i].where || a[i - 1].reg == a[i].reg', '1'),
    ('K5 the same register twice is refused', 'words', 'flight.c', 'a[i - 1].where != a[i].where || a[i - 1].reg == a[i].reg', 'a[i - 1].where != a[i].where'),
    ('K5 the field does not matter', 'words', 'flight.c', 'r / V4_LANE_BANK) * 8 + k, r}', 'r / V4_LANE_BANK) * 8, r}'),
    ('K6 after the period', 'rules', 'check.c', 'NEED((fast && i->op == OP_NOP) || out + h <= p->vcpl,', 'NEED(fast || out + h <= p->vcpl,'),
    ('K6 the latency of the lane', 'words', 'check.c', 'const int64_t out = t + (fast ? p->Lf : p->L);', 'const int64_t out = t + p->L;'),
    ('K7 the banks of the ports', 'rules', 'check.c', 'NEED(!fast && rd < V4_LANE_PORTS * V4_LANE_BANK,', 'NEED(!fast,'),
    ('K7 the lane to itself', 'rules', 'check.c', 'NEED(!fast && rd < V4_LANE_PORTS * V4_LANE_BANK,', 'NEED(rd < V4_LANE_PORTS * V4_LANE_BANK,'),
    ('K7 an FPGA without the lane', 'rules', 'check.c', 'NEED(b < p->cores + !!p->fast && (to = v4_core(p, f, b))->exists,', 'NEED(b < p->cores + !!p->fast && ((to = v4_core(p, f, b))->exists || b == p->cores),'),
    ('K8 a port of the lane', 'rules', 'check.c', 'MUST(fresh, "FPGA %u: two messages arrive together', 'MUST(fresh || b == p->cores, "FPGA %u: two messages arrive together'),
    ('K8 the network and the lane together', 'broken', 'check.c', 'b << 2) | f << 13 | 3, &fresh));\n  MUST', 'b << 2) | f << 13, &fresh));\n  MUST'),
    ('K8 the eight ports are one', 'words', 'check.c', '1u << 16 | rd / V4_LANE_BANK << 2', '1u << 16'),
    ('K9 a second write on its way', 'rules', 'flight.c', 'MUST((*w)[k - 1].seen <= (*w)[k].t,', 'MUST(1,'),
    ('K9 a read too early', 'rules', 'flight.c', 'MUST(!last || last->seen <= x.t,', 'MUST(1,'),
    ('K9 a read one cycle too early', 'rules', 'flight.c', 'MUST(!last || last->seen <= x.t,', 'MUST(!last || last->seen <= x.t + 1,'),
    ('K9 a read in the first good cycle is refused', 'words', 'flight.c', 'MUST(!last || last->seen <= x.t,', 'MUST(!last || last->seen < x.t,'),
    ('K9 without the crossing', 'rules', 'flight.c', 'return out + p->Sc + 1;', 'return out;'),
    ('K10 a carry', 'rules', 'flight.c', 'MUST(!carry || (last && last->carry),', 'MUST(1,'),
    ('K10 a carry of the period before', 'broken', 'flight.c', '(last && last->carry)', '(!last || last->carry)'),
    ('K11 a constant', 'rules', 'check.c', 'NEED(!(to->what[rd] & P_CONSTANT),', 'NEED(fast || !(to->what[rd] & P_CONSTANT),'),
    ('K12 two XSENDs in a cycle', 'rules', 'check.c', 'MUST(l->core.x[k - 1].t < l->core.x[k].t,', 'MUST(1,'),
    ('K12 a slot written twice', 'broken', 'check.c', 'NEED(!*s, "a slot written twice");', 'NEED(fast || !*s, "a slot written twice");'),
    ('K13 the fingerprint of the file', 'rules', CORE, 'if (n % 16 || strcmp(s, hex)) return INVALID("the file of the lane', 'if (n % 16) return INVALID("the file of the lane'),
    ('K13 two lanes', 'rules', CORE, 'if (m->lane[f]) return', 'if (0) return'),
    ('K13 a hole between two programs', 'rules', CORE, 'if (i != expected || k > rt->nlane - expected)', 'if (k > rt->nlane - expected)'),
    ('K13 words of nobody', 'rules', CORE, 'if (expected != rt->nlane) return', 'if (0) return'),
    ('K13 a register with two values', 'rules', 'check.c', 'MUST(!(x->what[a] & P_CONSTANT), "%s: register %u has two', 'MUST(1, "%s: register %u has two'),
    ('K13 the table of LUT', 'rules', 'check.c', 'MUST(N(i).n == 32,', 'MUST(N(i).n <= 32,'),
    ('K13 numbers that are not integers', 'rules', 'check.c', 'N(i).type != J_REAL && N(i).type != J_TRUE && N(i).type != J_FALSE, "with', '1, "with'),
    ('isa 105', 'rules', CORE, 'if (isa == 105) return', 'if (0) return'),
    ('isa 6', 'rules', CORE, 'if (isa != 4 && isa != 5 && isa != 104)', 'if (isa != 4 && isa != 5 && isa != 6 && isa != 104)'),
    # the names
    ('a register over 2047 in a core', 'broken', CORE, 'here ? LANE_REGISTERS : m->R', 'm->lane ? LANE_REGISTERS : m->R'),
    ('a name in a lane that is not there', 'broken', CORE, 'if (here ? !m->lane[v[0]] : ', 'if (here ? 0 : '),
    ('registers of the lane up to 2047', 'words', CORE, 'here ? LANE_REGISTERS : m->R', 'm->R'),
    ('a lane left from another program', 'words', 'backend.c', '  v->lane = NULL;                               /* another program must not find the lane of this one */\n  v->nlane = 0;\n', ''),
    # the writes
    ('the length of a slot', 'words', 'image.c', '= q->slot[s].n;', '= q->slot[s].n + 1;'),
    ('the lengths of an FPGA without the lane', 'words', 'image.c', 'if (!e && v->size.LF) e = write_lane', 'if (!e && v->size.LF && p->lane[f].core.exists) e = write_lane'),
    ('the lengths of an FPGA without the lane, on the CL', 'cl', 'image.c', 'if (!e && v->size.LF) e = write_lane', 'if (!e && v->size.LF && p->lane[f].core.exists) e = write_lane'),
    ('the lengths of a program without the lane, on the CL', 'cl', 'image.c', 'if (!e && v->size.LF) e = write_lane', 'if (!e && v->size.LF && p->fast) e = write_lane'),
    ('the lane written where there is none', 'words', 'image.c', 'if (!e && v->size.LF) e = write_lane', 'if (!e) e = write_lane'),
    ('the words of a slot: the high halves', 'words', 'image.c', 'q->slot[s].words, 2 * q->slot[s].n)', 'q->slot[s].words, q->slot[s].n)'),
    ('the words of a slot: all in the first', 'words', 'image.c', 'V4_LANE_WORD(s, 0, 0)', 'V4_LANE_WORD(0, 0, 0)'),
    ('the places of the slots', 'words', '../include/fnx_v4_map.h', '((uint32_t)(slot) << 13 |', '((uint32_t)(slot) << 12 |'),
    ('the places of the slots, on the CL', 'cl', '../include/fnx_v4_map.h', '((uint32_t)(slot) << 13 |', '((uint32_t)(slot) << 12 |'),
    ('the table of the lane', 'words', 'image.c', 'w[i] = q->core.table[i];', 'w[i] = 0;'),
    ('the first values of the lane', 'words', 'image.c', 'w[r] = q->core.exists ? q->core.init[r] : 0;', 'w[r] = 0;'),
    ('the registers that nobody uses, on the CL', 'cl', 'image.c', '  WRITE(CORE(p->cores, V4_SP_REG, 0), w, V4_LANE_REGISTERS);', '  if (q->core.exists) WRITE(CORE(p->cores, V4_SP_REG, 0), w, V4_LANE_REGISTERS);'),
    ('the upper half of the registers', 'words', 'image.c', '  WRITE(CORE(p->cores, V4_SP_REG, 0), w, V4_LANE_REGISTERS);', '  WRITE(CORE(p->cores, V4_SP_REG, 0), w, V4_REGISTERS);'),
    # the queue and the batches
    ('the queue: the lane counted at s + L', 'words', 'image.c', 'c == p->cores ? p->L - p->Lf : 0;', '0;'),
    ('the batches: the lane counted at s + Lf', 'words', 'check.c', 'if (t + p->L > *last) *last = t + p->L;', 'if (t + p->Lf > *last) *last = t + p->Lf;'),
    ('the collection: without the values of the lane', 'words', 'image.c', '  for (uint32_t c = 0; c <= p->cores; c++) {\n    const struct core *q', '  for (uint32_t c = 0; c < p->cores; c++) {\n    const struct core *q'),
]# Not in the list, because nobody could see them: each of these is looked at twice, by the core of the host program and by check.c, and the outcome is the same:
# NX x NY over 2,047; the number of slots; a program past the end of the file.

if __name__ == '__main__':
    sys.exit(faults.main())
