"""Closing proofs 1 and 4: the bench of uvm-registers/random_backdoor.py that also writes the memories by name: a random word, whole or
some bits of it, at random moments, with the chip that uses that word in the same cycles. Right after every write, and in the cycle after it, every
register and every word of every memory is read; the outputs in the cycle after it. The memories filled from a file are left out.
count_early.cpp counts the registers of the reads that the compiler does one cycle before and the writes that changed one of them: with --early there
must be some of both, or the run did not try the case.

Usage: as random_backdoor.py, and [--early]"""
import os
import re
import subprocess
import sys
import types

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'uvm-registers'))
import random_backdoor as RB  # noqa: E402

plain = RB.bench


def once(text, old, new):
    if text.count(old) != 1:
        sys.exit(f'random_backdoor.py has changed: {text.count(old)} times {old!r}')
    return text.replace(old, new)


def bench(top, clock, inputs, outputs, names, a):
    text = plain(top, clock, inputs, outputs, names, a)
    # half of the writes go to a memory, if the chip has one that can be written
    of = [k for k, x in enumerate(names) if x['memory'] and not x['no_write']]
    if not of:
        sys.exit('no memory of this chip can be written')
    for k in of:
        text = once(text, f'writable[{k}] = 0;', f'writable[{k}] = 1;')
    text = once(text, 'last_written = -1;', f'last_written = -1, word, memory_at = -9; int mems [{len(of)}] = \'{{{", ".join(map(str, of))}}};')
    text = once(text, "    k = $unsigned($random(seed)) % $size(names);\n",
                "    k = $random(seed) & 1 ? mems[$unsigned($random(seed)) % $size(mems)] : $unsigned($random(seed)) % $size(names);\n")
    text = once(text, 's = names[k]; w = width[k]; last_written = k;\n',
                's = names[k]; w = width[k]; if (!memory[k]) last_written = k;\n'
                '      else begin\n'
                '        // half of the times one of the first 8 words\n'
                '        word = $unsigned($random(seed)) % ((first[k] < last[k] ? last[k] - first[k] : first[k] - last[k]) + 1);\n'
                '        if ($random(seed) & 1) word = word % 8;\n'
                '        s = $sformatf("%s[%0d]", s, word + (first[k] < last[k] ? first[k] : last[k])); memory_at = cycle;\n'
                '      end\n')
    text = once(text, 'step = cycle % 64 == 63 ? 1', 'step = cycle % 64 == 63 || cycle - memory_at < 2 ? 1')
    # not the outputs right after a write: the nets of the bench get their value later in the same instant, in the chip and in the wrapper
    text = once(text, f'    $display("{" %0h" * len(outputs)}"', f'    if (what == "after") $display(""); else $display("{" %0h" * len(outputs)}"')
    return once(text, 'uvm_hdl_deposit(s, v));\n', 'uvm_hdl_deposit(s, v));\n      if (memory[k]) show("after");\n')


def popen(command, **more):
    """the build of the wrapper has count_early.cpp too"""
    if any(x.endswith('uvm_hdl_fnx.cpp') for x in command):
        command = [*command, os.path.join(HERE, 'count_early.cpp'), '-LDFLAGS', '-Wl,--wrap=fnxn_scrivi_parola']
    return subprocess.Popen(command, **more)


def main():
    early = '--early' in sys.argv
    sys.argv = [x for x in sys.argv if x != '--early']
    RB.bench, RB.subprocess = bench, types.SimpleNamespace(Popen=popen, STDOUT=subprocess.STDOUT)
    RB.main()
    work = sys.argv[sys.argv.index('--work') + 1]
    row = re.search(r'EARLY (\d+) .*, (\d+) refused, (\d+) changed.*', open(os.path.join(work, 'wrapper.err')).read())
    print('  ' + row.group(0))
    if int(row.group(2)) or early and not (int(row.group(1)) and int(row.group(3))):
        sys.exit('DIFFERENT: a write was refused, or no early read was tried')


if __name__ == '__main__':
    main()
