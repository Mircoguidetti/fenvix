"""Test 7: an error is put in a copy of our sources, one at a time, and the test named beside it must see it.
The copy is outside the repository; the sources are not touched.

Usage: python3 faults.py [--only TEXT…] [--processes 4]     (TEXT: a piece of the name of the fault or of its test)"""
import argparse
import concurrent.futures
import os
import shutil
import signal
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import circuit  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
HOST = os.path.dirname(HERE)
WORK = os.path.join(os.environ.get('HOST_V4_BUILD', '/tmp/host-v4'), 'faults')
TESTS = {'loader': ['loader.py', '--only', 'edges', 'storms', 'machine', '--programs', '4', '--processes', '1'],
         'filled': ['loader.py', '--only', 'images', 'pieces', 'both', '--programs', '20', '--processes', '1'],
         'words5': ['filled.py', 'words', '--programs', '30', '--processes', '1'],
         'mixed': ['filled.py', 'runs', '--sequences', '40', '--processes', '1', '--one'],
         'mixed5': ['filled.py', 'runs5', '--sequences', '40', '--processes', '1', '--one'],
         'runs': ['runs.py', '--sequences', '160', '--first', '20000', '--processes', '1', '--one'],
         'cl': ['cl.py', '--sequences', '16', '--first', '30000', '--processes', '1', '--one'],
         'reset': ['reset.py', '--cases', '6', '--processes', '1', '--one'],
         'map': ['map.py', '--groups', 'cl', 'rereads'],
         'ring': ['map.py', '--groups', 'ring'],
         'pause': ['runs.py', '--sequences', '40', '--first', '2720', '--processes', '1', '--one'],
         'dead': ['cl.py', '--sequences', '6', '--first', '30000', '--processes', '1', '--one', '--often', 'dead_state'],
         'loads': ['cl.py', '--sequences', '6', '--first', '30000', '--processes', '1', '--one', '--often', 'bad_loads'],
         'lost': ['cl.py', '--sequences', '24', '--first', '61000', '--processes', '1', '--one', '--often', 'lost_access'],
         'late': ['cl.py', '--sequences', '4', '--first', '71000', '--processes', '1', '--one', '--often', 'late_words'],
         'opening': ['cl.py', '--openings', '6', '--fpgas', '2', '--kind', '1', '--processes', '1', '--one'],
         'start': ['map.py', '--groups', 'start'],
         'third': ['cl.py', '--openings', '2', '--fpgas', '3', '--kind', '1', '--among', '79', '111', '--processes', '1', '--one'],
         'programs': ['cl.py', '--sequences', '80', '--first', '60000', '--steps', '1', '--processes', '1', '--one'],
         'clock': ['map.py', '--groups', 'clock'],
         'loses': ['cl.py', '--sequences', '16', '--first', '100', '--steps', '1', '--often', 'lost_clock', '--processes', '1', '--one'],
         'bell': ['cl.py', '--sequences', '8', '--first', '30000', '--processes', '1', '--one', '--trouble', '8']}
CORE = os.path.join('..', '..', 'runtime-host', 'src', '')          # the core of the host program
OTHERS = 'fnxs_host.h'                                              # of scambio-pcim: not ours, but the clearing of the rings is there
# name, test, file, text, instead (the text must be there exactly once)
FAULTS = [
    ('only one period of the calendar', 'loader', 'image.c', 'if (periods++ && (delay == before || delay < V + s[0].when)) break;', 'periods++; break;'),
    ('queue margin without DT', 'loader', 'image.c', 'free_after = V4_QUEUE_MARGIN + v->size.DT', 'free_after = V4_QUEUE_MARGIN'),
    ('queue margin one less', 'loader', 'image.c', 'free_after = V4_QUEUE_MARGIN + v->size.DT', 'free_after = V4_QUEUE_MARGIN - 1 + v->size.DT'),
    ('a set forgets when it grows', 'loader', 'check.c', 'for (size_t i = 0; i < s->cap; i++) if (s->x[i]) TRY(put(v, &z, s->x[i], fresh));', ''),
    ('use of the memory not noted', 'loader', 'check.c', 'if (i->op == OP_LLD || i->op == OP_LST) me->uses_memory = 1;', ''),
    ('deadline one more', 'loader', 'check.c', '"scadenza", 0, p->vcpl - 1,', '"scadenza", 0, p->vcpl,'),
    ('conditions seen badly', 'loader', 'check.c', 'seen |= 1u <<', 'seen = 1u <<'),
    ('warning of the most', 'loader', 'image.c', 'else if (most > V)', 'else if (most >= V)'),
    ('warning of the least', 'loader', 'image.c', 'if (least > V)', 'if (least >= V)'),
    # images and memories cut in pieces
    ('isa 105 is out of range', 'words5', 'check.c', 'FIELD("isa", 4, 105,', 'FIELD("isa", 4, 104,'),
    ('isa 105 without the rules of the lane', 'words5', 'check.c', 'p->fast = isa % 100 == 5;', 'p->fast = isa == 5;'),
    ('isa 104 with the rules of the lane', 'filled', 'check.c', 'p->fast = isa % 100 == 5;', 'p->fast = isa != 4;'),
    ('isa 105 without the file of the lane', 'words5', CORE + 'program.c', '  isa %= 100;\n', '  if (isa == 104) isa = 4;\n'),
    ('the images of isa 105 are not read', 'words5', CORE + 'program.c', 'rt->with_images = isa >= 100;', 'rt->with_images = isa == 104;'),
    ('the core of a piece may have no memory', 'filled', 'check.c', '    else for (uint32_t k = fnx_json_child(D, pieces); k; k = N(k).next) TRY(memory_in(v, k));\n', ''),
    ('only the core of the first piece is looked at', 'filled', 'check.c', 'k; k = N(k).next) TRY(memory_in(v, k));', 'k; k = 0) TRY(memory_in(v, k));'),
    ('the memories start from 0', 'filled', CORE + 'run.c', '!(e = fnx_write_images(rt))', '1'),
    ('only the first image is written', 'filled', CORE + 'state.c', 'for (uint32_t i = 0; i < rt->nmem && !e; i++)\n    if (rt->mem[i].image)', 'for (uint32_t i = 0; i < rt->nmem && i < 1 && !e; i++)\n    if (rt->mem[i].image)'),
    ('derived registers of empty memories', 'mixed', CORE + 'run.c', 'e = fnx_recompute(rt, &read, &write);\n  free', 'e = 0;\n  free'),
    ('derived registers of empty memories, with the lane', 'mixed5', CORE + 'run.c', 'e = fnx_recompute(rt, &read, &write);\n  free', 'e = rt->lane ? 0 : fnx_recompute(rt, &read, &write);\n  free'),
    ('every entry of a bank in the first place', 'mixed', CORE + 'state.c', '  p.a += entry % m->bank;\n', ''),
    ('slices and banks exchanged', 'mixed', CORE + 'state.c', 'entry / m->bank * m->wpe + k]', 'k * ((m->entries - 1) / m->bank + 1) + entry / m->bank]'),
    ('every piece in the first FPGA', 'filled', CORE + 'state.c', 'e = write_port(rt, x.f, x.a, rt->group, many);', 'e = write_port(rt, 0, x.a, rt->group, many);'),
    ('every bank with the entries of the first', 'filled', CORE + 'state.c', 'entry += many; n -= many; done += many;', 'entry += many; n -= many;'),
    ('the high half of a cut entry', 'filled', CORE + 'state.c', 'rt->group[z] = out[(done + z) * p + k / 2] >> 16 * (k % 2) & 0xffff;', 'rt->group[z] = out[(done + z) * p + k / 2] & 0xffff;'),
    ('the pieces read from the first FPGA', 'mixed', CORE + 'state.c', 'read_port(rt, x.f, x.a, rt->group, many)', 'read_port(rt, 0, x.a, rt->group, many)'),
    ('one attempt', 'loader', 'backend.c', '#define ATTEMPTS 3', '#define ATTEMPTS 1'),
    ('no reset before loading', 'loader', 'backend.c', 'if (!v->clean) TRY(v->port.reset(v->port.x, v->err));', ''),
    ('sizes not compared', 'loader', 'backend.c', 'if (memcmp(&s, &v->size, sizeof s))', 'if (0)'),
    # where things are
    ('registers without the two places', 'runs', 'places.c', '? r ^ (uint32_t)(k & 1) : r', '? r : r'),
    ('mailbox of the other cycle', 'runs', 'places.c', '.place + (k & 1))};', '.place + (~k & 1))};'),
    ('only one mailbox per word', 'runs', 'places.c', 'low++, n++)', 'low = v->nmail, n++)'),
    ('held inputs in one copy', 'runs', 'backend.c', 'two, 2, err));', 'two, 1, err));'),
    ('cycle not written', 'runs', 'backend.c', 'const uint64_t low = (uint32_t)j,', 'const uint64_t low = (uint32_t)j ^ 2,'),
    ('run number not written', 'runs', 'backend.c', 'const uint64_t low = (uint32_t)j, run = v->run;', 'const uint64_t low = (uint32_t)j, run = v->run + 1u;'),
    ('state read in pieces, from the same place', 'runs', 'backend.c', 'v->port.read(v->port.x, fpga, a + i, w, k, err)', 'v->port.read(v->port.x, fpga, a, w, k, err)'),
    ('state written in pieces, in the same place', 'runs', 'backend.c', 'v->port.write(v->port.x, fpga, a + i, w, k, err)', 'v->port.write(v->port.x, fpga, a, w, k, err)'),
    # start
    ('run number that does not change', 'runs', 'run.c', '  v->run++;\n', ''),
    ('one cycle more', 'runs', 'run.c', 'V4_R_N, r->c->N', 'V4_R_N, r->c->N + 1'),
    ('conditions not written', 'runs', 'run.c', 'V4_R_MASK, r->c->mask', 'V4_R_MASK, 0'),
    ('held not written', 'runs', 'run.c', 'V4_R_HELD, r->c->held != 0', 'V4_R_HELD, 0'),
    # inputs and credits
    ('inputs without credits', 'runs', 'run.c', 'if (v->flying[batch] >= v->p.Q) return 0;', ''),
    ('inputs of the cycle after', 'runs', 'run.c', '(uint32_t)(r->c->j0 + r->asked - 1)', '(uint32_t)(r->c->j0 + r->asked)'),
    ('high half of the inputs', 'runs', 'run.c', '>> 16 * (b->e[i].word % 2));', '>> 0);'),
    ('a refused batch is lost', 'runs', 'run.c', 'if (gone) {', 'if (1) {'),
    ('reactive bench asked early', 'runs', 'run.c', '(r->c->reactive && r->asked > r->delivered)', '0'),
    ('inputs too far ahead', 'runs', 'run.c', '|| r->asked >= r->delivered + GROUPS', ''),
    ('credits never taken', 'runs', 'run.c', 'v->flying[lot]--;', ''),
    ('credit that nobody spent', 'runs', 'run.c', ' || !v->flying[lot])', ')'),
    # outputs
    ('credit of the outputs not given back', 'runs', 'run.c', 'return *has == 1 ? give_back(v, m->lot) : 0;', 'return 0;'),
    ('credit of the far outputs not given back', 'runs', 'run.c', 'TRY(give_back(v, v->to_host[i]));', ''),
    ('credit of the far outputs given back at once', 'runs', 'run.c', '*has = c < r->delivered + AHEAD ? 1 : 2;', '*has = 1;'),
    ('low half of the outputs', 'runs', 'run.c', '(uint32_t)m->d[i] << 16 * (b->e[i].word % 2)', '(uint32_t)m->d[i]'),
    ('outputs not emptied', 'runs', 'run.c', 'memset(s->val, 0, 4 * v->p.out.words32);', ''),
    ('outputs before their inputs are asked', 'runs', 'run.c', 'if (!r->c->held && r->asked <= r->delivered) break;', ''),
    ('word of the conditions ignored', 'runs', 'run.c', 'if (s->word & r->c->mask) r->end = c + 1;', ''),
    ('word of the conditions without the mask', 'runs', 'run.c', 'if (s->word & r->c->mask) r->end', 'if (s->word) r->end'),
    ('batch not in the program', 'runs', 'run.c', '!b || b->to != V4_HOST || b->from != f || m->lines != b->rows', '0'),
    ('number of rows', 'runs', 'run.c', ' || m->lines != b->rows)', ')'),
    ('batch of an old run', 'runs', 'run.c', 'if (m->run != v->run)', 'if (0)'),
    ('batch that arrives twice', 'runs', 'run.c', 'if (*has) return v4_fail', 'if (0) return v4_fail'),
    ('batch of a far cycle', 'runs', 'run.c', 'if (c >= r->end || c >= r->delivered + AHEAD + (uint64_t)p->Q)', 'if (0)'),
    # end, errors, between two programs
    ('error bits not read', 'runs', 'run.c', 'if (!e) continue;', 'continue;'),
    ('errors of the port not asked', 'runs', 'run.c', 'return v->port.check(v->port.x, v->err);', 'return 0;'),
    ('it waits forever', 'runs', 'run.c', 'if (r->late) return too_long(r);', ''),
    ('it does not wait for the stop', 'runs', 'run.c', 'if (r->stopped && r->delivered == r->end) return 0;', 'if (r->delivered == r->end) return 0;'),
    ('the machine believed clean after an error', 'runs', 'run.c', 'if (e) v->clean = 0;\n  else v->j', 'if (!e) v->j'),
    ('no reset before another program', 'runs', 'backend.c', ' && !(e = v->port.reset(v->port.x, err))) v->clean = 1;', ' && !(e = v4_drain(v))) v->clean = 1;'),
    ('no wait before loading', 'runs', 'backend.c', 'if (v->clean && v4_drain(v)) v->clean = 0;\n  for (int', 'for (int'),
    ('credits of a batch of another FPGA', 'runs', 'run.c', ' || v->p.b[lot].to != f', ''),
    ('the time is over at the first look', 'runs', 'run.c', 'if (r->late) return too_long(r);', 'return too_long(r);'),
    ('the end without the last cycle', 'runs', 'run.c', 'if (done != r->end || x[0] != V4_STOPPED)', 'if (x[0] != V4_STOPPED)'),
    ('a mask that nobody looks at', 'runs', 'run.c', 'if (r->c->mask && !v->p.has_stop) return', 'if (0) return'),
    ('credits that do not leave, in a run', 'runs', 'run.c', '    TRY(v->port.flush(v->port.x, v->err));\n    if (r->busy)', '    if (r->busy)'),
    ('credits that do not leave, between two programs', 'runs', 'run.c', '    TRY(v->port.flush(v->port.x, v->err));\n    TRY(nothing', '    TRY(nothing'),
    ('mailboxes by register', 'runs', 'places.c', ': x->word < y->word ? -1 : x->word > y->word;', ': 0;'),
    ('every output has a place', 'runs', 'places.c', 'return ((fnx_v4 *)x)->p.arrives[output];', 'return (void)x, (void)output, 1;'),
    ('it does not look at the departures', 'runs', 'run.c', 'if (n) return *nothing = 0;', ''),
    # the port towards the real CL: words
    ('blocks written in the same place', 'cl', 'cl.c', 'write_block(c, f, a + i, d + i,', 'write_block(c, f, a, d + i,'),
    ('blocks read from the same place', 'cl', 'cl.c', '(uint64_t)(a + i) * V4_DMA_BYTES, d + i', '(uint64_t)a * V4_DMA_BYTES, d + i'),
    ('words that have arrived not counted', 'cl', 'cl.c', 'if (!e && now - before == n) return 0;', 'if (!e) return 0;'),
    ('lost words waited for ever', 'cl', 'cl.c', 'aws_now() - since > WRITES_LAND_NS', 'since == 1'),
    ('a DMA that moves less, writing', 'cl', 'aws.c', 'pwrite(file, data + done, bytes - done, at)', 'pwrite(file, data + done, bytes - done, (off_t)address)'),
    ('a DMA that moves less, reading', 'cl', 'aws.c', 'pread(file, data + done, bytes - done, at)', 'pread(file, data, bytes - done, at)'),
    ('signals while the DMA moves', 'cl', 'aws.c', 'pthread_sigmask(SIG_SETMASK, &all, &before)', 'pthread_sigmask(SIG_BLOCK, NULL, &before)'),
    ('the DMA of the first slot', 'cl', 'aws.c', 'b->to_card = fpga_dma_open_queue(FPGA_DMA_XDMA, slot, 0, false);', 'b->to_card = fpga_dma_open_queue(FPGA_DMA_XDMA, 0, 0, false);'),
    ('the registers of the first slots', 'cl', 'cl.c', 'aws_attach(&c->b[f], c->xs.slot[f])', 'aws_attach(&c->b[f], (int)f)'),
    # batches, credits, errors
    ('rows of a batch', 'reset', 'cl.c', 'memcpy(b->d, c->lot.d, 64 * (size_t)c->lot.lines);', 'memcpy(b->d, c->lot.d, 64);'),
    ('a batch that finds no room', 'ring', 'cl.c', 'b->lines, b->d) == 1;', 'b->lines, b->d) >= 0;'),
    ('credits that do not leave by themselves', 'cl', 'cl.c', '  fnxs_flush(&c->xs.host);\n', ''),
    ('errors of the exchange on the host', 'bell', 'cl.c', 'const uint32_t e = c->xs.host.error;', 'const uint32_t e = 0 * c->xs.host.error;'),
    ('registers of the exchange that cannot be reached', 'reset', 'cl.c', 'return c->xs.register_errors == c->refused ? 0', 'return c ? 0'),
    ('errors of the CL not read', 'cl', 'cl.c', 'if (cl | exchange)', 'if (exchange)'),
    ('errors of the exchange not read', 'cl', 'cl.c', 'if (cl | exchange)', 'if (cl)'),
    ('a register that does not answer is believed', 'cl', 'cl.c', '  return does_not_answer(c, f, err);\n}\n/* The clock', '  return 0;\n}\n/* The clock'),
    ('a register that does not answer is not asked again', 'start', 'cl.c', 'for (int i = 0; i < LOOKS; i++) {\n    if (aws_peek', 'for (int i = 0; i < 1; i++) {\n    if (aws_peek'),
    ('a count of the words that has not come', 'map', 'cl.c', 'TRY(peek(c, f, V4_CL_WORDS, &before, err));', '(void)peek(c, f, V4_CL_WORDS, &before, err);'),
    ('a count of the words that ends at all ones', 'map', 'cl.c', 'if (before + n == UINT32_MAX) {', 'if (0) {'),
    ('the word more on the registers before', 'map', 'cl.c', 'V4_MACHINE(V4_Z_REG, V4_R_ERRORS), &nothing', 'V4_MACHINE(V4_Z_REG, V4_R_J), &nothing'),
    ('a register that is all ones', 'map', 'cl.c', 'if (v != UINT32_MAX) return e;', 'return e;'),
    ('a register that does not answer to the DMA either', 'map', 'cl.c', ' || *d == UINT64_MAX ? e : 0;', ' ? e : 0;'),
    ('a register that the DMA cannot read', 'map', 'cl.c', 'return aws_dma_read(&c->b[f], (uint64_t)a * V4_DMA_BYTES, d, V4_DMA_BYTES) ||', 'return (0 & aws_dma_read(&c->b[f], (uint64_t)a * V4_DMA_BYTES, d, V4_DMA_BYTES)) ||'),
    ('a DMA that fails half way', 'dead', 'aws.c', 'return done == bytes ? 0 : -1;', 'return done ? 0 : -1;'),
    ('errors not read again after the last state', 'runs', 'run.c', '  TRY(v4_errors(v));\n  r->polled', '  if (!stopped) TRY(v4_errors(v));\n  r->polled'),
    ('all ones written without counting them', 'map', 'cl.c', '*d < UINT32_MAX) return', '!(*d >> 32)) return'),
    ('signals that stay blocked', 'cl', 'aws.c', '  (void)pthread_sigmask(SIG_SETMASK, &before, NULL);\n', ''),
    ('any CL is good', 'cl', 'cl.c', 'if (id != V4_CL_IDENTITY || version != V4_CL_VERSION_1)', 'if (0)'),
    ('the slot that does not stop', 'cl', 'cl.c', 'if (fnxs_status(&c->xs.host, f) != FNXS_STOPPED) n +=', 'if (fnxs_status(&c->xs.host, f) == FNXS_STOPPED) n +='),
    # the clock of the cores: only on a circuit that has it
    ('the answer of a CL without clock is believed', 'clock', 'cl.c', '? has_clock(c, f, &(uint32_t){0}, err) : 0;', '? 0 : 0;'),
    ('the clock is not looked at after a DMA', 'loses', 'cl.c', '  TRY(has_clock(c, f, &(uint32_t){0}, err));\n', ''),
    ('no time for the clock to start', 'clock', 'cl.c', '#define CLOCK_STARTS_NS 1000000u', '#define CLOCK_STARTS_NS 0u'),
    ('FPGAs with two different clocks', 'clock', 'cl.c', 'if (clock != first)', 'if (0)'),
    ('a register that is worth what the CL answers without clock', 'map', 'cl.c', '? has_clock(c, f, &(uint32_t){0}, err) : 0;', '? does_not_answer(c, f, err) : 0;'),
    ('the word more from a page that cannot be written', 'map', 'cl.c', '  uint64_t nothing = 0; ', '  static const uint64_t nothing = 0; '),
    # reset
    ('reset: the exchange stays on', 'reset', 'cl.c', 'if (fnxs_turn_off(h)) return does_not_stop(c, err);', '(void)does_not_stop;'),
    ('reset: the cores are not', 'reset', 'cl.c', 'TRY(write_and_look(c, f, V4_CL_RESET, 1, 1, err));', ''),
    ('reset: the cores stay in it', 'reset', 'cl.c', 'TRY(write_and_look(c, f, V4_CL_RESET, 0, 0, err));', ''),
    ('reset: only the first FPGA', 'reset', 'cl.c', 'TRY(write_and_look(c, f, V4_CL_RESET, 1, 1, err));', 'TRY(write_and_look(c, 0, V4_CL_RESET, 1, 1, err));\n    TRY(write_and_look(c, 0, V4_CL_RESET, 0, 0, err));'),
    ('reset: the errors stay', 'reset', 'cl.c', 'TRY(write_and_look(c, f, V4_CL_ERRORS, V4_CL_ALL_ERRORS, 0, err));', ''),
    ('reset: no millisecond', 'reset', 'cl.c', '  h->p.wait_us(h->p.ctx, 1000);\n', ''),
    ('reset: the rings are not cleared', 'reset', OTHERS, 'for (int i = 0; i < 9; i++) if (i < h->n || i == FNXS_HOST) memset(h->virt[i], 0, fnxs_bell_offset(h->a) + 64);', ''),
    ('reset: the messages read again are forgotten', 'map', 'cl.c', 'c->rereads = count_rereads(c);', ''),
    # what the reviewers have found
    ('a dead card read with the engine stopped', 'dead', 'cl.c', 'if (d[i] == UINT64_MAX)', 'if (0)'),
    ('a DMA that fails while it reads', 'dead', 'cl.c', 'if (aws_dma_read(&c->b[f]', 'if (0 & aws_dma_read(&c->b[f]'),
    ('the messages that the host reads again', 'map', 'cl.c', 'n += c->xs.host.rereads;', ''),
    ('the messages that the FPGAs read again', 'map', 'cl.c', '    n += v;\n', ''),
    ('reset: only the FPGAs of the program', 'reset', 'cl.c', 'all = (uint32_t)h->all;', 'all = (uint32_t)h->n;'),
    ('reset: the errors of before are not told', 'loads', 'cl.c', 'TRY(peek(c, f, V4_CL_ERRORS, &c->before[f], err));', ''),
    ('any version of the CL is good', 'cl', 'cl.c', ' || version != V4_CL_VERSION_1', ''),
    ('files of the DMA left open', 'cl', 'aws.c', '  if (b->to_card >= 0) close(b->to_card);\n', ''),
    ('a register written is not looked at', 'start', 'cl.c', 'return write_and_look(c, f, direct(a), v, v, err);', 'return poke(c, f, direct(a), v, err);'),
    ('the mask written is not looked at', 'start', 'cl.c', 'if (a == V4_MACHINE(V4_Z_REG, V4_R_START)) return', 'if (a == V4_MACHINE(V4_Z_REG, V4_R_START) || a == V4_MACHINE(V4_Z_REG, V4_R_MASK)) return'),
    ('registers looked at only once', 'cl', 'cl.c', '#define LOOKS 8', '#define LOOKS 1'),
    ('a register of the exchange written is not looked at', 'opening', 'cl.c', '  c->xs.register_errors++;', ''),
    ('the exchange is turned on with a register that is wrong', 'opening', 'cl.c', 'if (reg == FNXS_R_COMMAND && v && c->xs.register_errors != c->refused) return;', ''),
    ('only the first word that is read is looked at', 'dead', 'cl.c', 'if (d[i] == UINT64_MAX)', 'if (!i && d[i] == UINT64_MAX)'),
    ('a count of the messages read again that has not come', 'map', 'cl.c', '&v, text)) return FNX_REREADS_UNKNOWN;', '&v, text)) v = 0;'),
    ('a count unknown that starts again', 'map', 'cl.c', '  if (!c->on || n == FNX_REREADS_UNKNOWN) return n;', '  if (!c->on) return n;'),
    ('messages read again counted twice', 'map', 'cl.c', '  c->on = 0;\n', ''),
    ('no time for the words to arrive', 'late', 'cl.c', '#define WRITES_LAND_NS 100000000u', '#define WRITES_LAND_NS 0u'),
    ('the registers of the third FPGA not looked at', 'third', 'cl.c', '  for (int i = 0; i < LOOKS; i++) if (c', '  if (f == 2) return;\n  for (int i = 0; i < LOOKS; i++) if (c'),
    ('half of the addresses of the rings not looked at', 'third', 'cl.c', '  for (int i = 0; i < LOOKS; i++) if (c', '  if (reg >= 32 && reg % 2) return;\n  for (int i = 0; i < LOOKS; i++) if (c'),
    ('the time is looked at after the words', 'late', 'cl.c', '    if (late) return e ?', '    if (late | (aws_now() - since > WRITES_LAND_NS)) return e ?'),
    ('another program without a reset', 'runs', 'backend.c', '!(e = v4_check(v, doc, instructions, n)) && !(e = v->port.reset(v->port.x, err))', '!(e = v4_check(v, doc, instructions, n))'),
    ('another program without a reset, on the CL', 'programs', 'backend.c', '!(e = v4_check(v, doc, instructions, n)) && !(e = v->port.reset(v->port.x, err))', '!(e = v4_check(v, doc, instructions, n))'),
    ('the CL of the first FPGA only', 'cl', 'cl.c', 'if (id != V4_CL_IDENTITY || version', 'if (f) continue;\n    if (id != V4_CL_IDENTITY || version'),
    ('BAR0 left attached', 'cl', 'aws.c', '  if (b->bar >= 0) (void)fpga_pci_detach(b->bar);\n', ''),
    ('an error after one pause of the host', 'pause', 'run.c', '    r->late = 1;\n    r->moved = r->polled;\n', '    r->late = 1;\n    r->polled -= v->o.poll_ns;\n'),
]
# Not in the list, because nobody could see them:
# - run.c, a run from another cycle than the one of the machine is refused: the core of the host program never asks for it;
# - run.c, the inputs of a cycle after the stop are not sent: the machine would throw them away and give the credit back, only slower;
# - run.c, an FPGA that goes on after the word that stops the run (`r->arrived > r->end`, `done > r->end`): without one of the two checks, or
#   without both, the run ends with an error all the same, the one of the time; only later and with a poorer text;
# - run.c, the state read before j: it could be harmful if a "stopped" of before the start could still be read. This circuit executes the start
#   before it answers a read that comes after it; if the shell of AWS keeps that order is not written anywhere (PIANO.md §9), so j is read first;
# - run.c, the time that is over (`late`) is not given back after a batch, or when the registers move, or is compared with the start of the
#   round: at worst a false error at the second long pause of the host within one wait, see `wait_ns` in fnx_v4.h;
# - cl.c, the cores of the FPGAs that the program does not use stay in the reset: whoever opens them later resets them all;
# - cl.c, an exchange that has not been turned on is an error in cl_reset: whatever makes it so has already been seen in the registers;
# - run.c, where the FPGA that is most behind is (`least`), and the cycle t among the things that move (`x[2]`): they make a run without outputs
#   go on earlier, and a machine that waits inside a cycle not look still; only the time changes;
# - cl.c, cl_reset does not wait for `stopped`: tried, and nothing changes. The reset of the cores makes no harm to an exchange that is still
#   ending its last writes, 1 ms goes by all the same before the rings are touched, and fnxs_turn_on looks at `stopped` again by itself.


def one(fault):
    """(name, test, what happened, seen); without a text to change it is the library as it is"""
    name, test, file, old, new = fault
    d = os.path.join(WORK, f"{os.getpid()}-{name.replace(' ', '_')}", 'host-v4')
    shutil.rmtree(os.path.dirname(d), ignore_errors=True)
    for part in ('src', 'include', 'tests'):
        shutil.copytree(os.path.join(HOST, part), os.path.join(d, part), ignore=shutil.ignore_patterns('__pycache__'))
    core = os.path.join(os.path.dirname(HOST), 'runtime-host'), os.path.join(os.path.dirname(d), 'runtime-host')
    if 'runtime-host' in file:                                      # the core of the host program: `host-lane/faults.py`
        shutil.copytree(*core, ignore=shutil.ignore_patterns('__pycache__', 'build'))
    else:
        os.symlink(*core)
    for part in ('scambio-pcim', 'exchange-shell'):
        shutil.copytree(os.path.join(os.path.dirname(HOST), part, 'host'), os.path.join(os.path.dirname(d), part, 'host'), ignore=shutil.ignore_patterns('__pycache__'))
    shutil.copy(os.path.join(HOST, 'Makefile'), d)
    path = os.path.join(d, 'src', file) if file != OTHERS else os.path.join(os.path.dirname(d), 'scambio-pcim', 'host', file)
    with open(path) as f:
        text = f.read()
    if old and text.count(old) != 1:
        return name, test, 'a fault that cannot be tried', f'the text to change is there {text.count(old)} times'
    with open(path, 'w') as f:
        f.write(text.replace(old, new) if old else text)
    r = subprocess.run(['make', '-s', 'build/tests.so', 'CFLAGS=-std=c11 -O2 -fPIC'], cwd=d, capture_output=True, text=True)
    if r.returncode:
        return name, test, 'a fault that cannot be tried', 'it does not compile: ' + r.stderr[-300:]
    env = dict(os.environ, HOST_V4_SOURCES=d, FNXRT_LIB=os.path.join(d, 'build', 'tests.so'), HOST_V4_BUILD=os.path.dirname(d), PYTHONDONTWRITEBYTECODE='1')
    p = subprocess.Popen([sys.executable, os.path.join(HERE, TESTS[test][0]), *TESTS[test][1:]], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, start_new_session=True)
    try:
        out, _ = p.communicate(timeout=900)
        lines = out.splitlines() or ['']
        why = [x for x in lines if x.startswith('DIFFERENT')]
        got = 'a fault that cannot be tried' if any('does not build' in x for x in why) else 'seen' if p.returncode and why else 'missed' if not p.returncode and lines[-1] == 'RIGHT' else 'the test has not worked'
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)                            # it and its own processes
        p.wait()
        got, why = 'seen', ['it never ends']
    shutil.rmtree(os.path.dirname(d))
    return name, test, got, (why or lines[-1:])[0][:150]


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--only', nargs='*', default=[])
    a.add_argument('--part', type=int, nargs=2, default=(0, 1), help='i n: one fault in n, from the i-th')
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    todo = [x for x in FAULTS if not a.only or any(t in x[0] or t == x[1] for t in a.only)][a.part[0]::a.part[1]]
    if not circuit.two_clocks():
        todo = [x for x in todo if x[1] not in ('clock', 'loses')]
        print('this circuit has one clock only: the faults of the clock of the cores are not tried')
    bad = 0
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        # first the library without a fault: a test that fails anyway sees nothing
        lost = [x[0] for x in FAULTS if x[2] != OTHERS and open(os.path.join(HOST, 'src', x[2])).read().count(x[3]) != 1]
        if lost:
            print('the text to change is not there once:', *lost, sep='\n  ')
            return 1
        for name, test, got, why in pool.map(one, [('no fault ' + t, t, 'run.c', '', '') for t in sorted({x[1] for x in todo})]):
            print(f'{"right" if got == "missed" else "WRONG: " + got:7} {test:7} {name}: {why}', flush=True)
            if got != 'missed':
                return 1
        for name, test, got, why in pool.map(one, todo):
            bad += got != 'seen'
            print(f'{got if got == "seen" else got.upper():7} {test:7} {name}: {why}', flush=True)
    print(f'{len(todo) - bad} of {len(todo)} seen')
    print('WRONG' if bad or not todo else 'RIGHT')
    return bool(bad or not todo)


if __name__ == '__main__':
    sys.exit(main())
