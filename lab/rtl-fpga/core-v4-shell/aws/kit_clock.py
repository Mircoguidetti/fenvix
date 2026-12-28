#!/usr/bin/env python3
"""On the machine of AWS, after create_new_cl.py: puts the clock of the cores in the copy of the kit that is there. The kit reads the constraints by
file name, and has one line that would hide the crossing: every text is looked for in its own scripts, and if it is not there once this program stops
and nothing is built.

   kit_clock.py --shell DCP          only prints the names of the clocks of that shell, one for each line (shell_clocks.txt is made like this)
   kit_clock.py KIT CL FILES MHZ [cascade]
      KIT    folder of aws-fpga; CL: folder of our CL inside it; FILES: where cl_timing_user.xdc and check_crossings.tcl are; MHZ of the cores
      cascade   also turns on the line of the kit that lets the generator take its input from the other end of the chip (mmcm_cascade.xdc)

   1. cl_timing_user.xdc goes where the synthesis script reads it, under the name written in that script;
   2. set_clock_groups of cl_ddr_timing_aws.xdc is removed. Without the DDR its second group is empty, and one group alone is asynchronous to every other
      clock (UG903): no path between the two clocks would be timed. Only if the DDR is off in our top;
   3. our clock has a name that no clock of the shell has. The two circuits meet only in link_design, 35 minutes and a synthesis later, and there the
      second clock with the same name does not get it (Constraints 18-870): on 28/12/2026 that stopped the run. The names are read in the shell that
      the kit has just downloaded;
   4. check_crossings.tcl runs after synth_design and, in the implementation, before opt_design: an error there stops Vivado."""
import os
import re
import shutil
import sys
import zipfile

SHELL = os.path.join('hdk', 'common', 'shell_stable', 'build')


def once(text, pattern, what):
    found = list(re.finditer(pattern, text, re.M))
    if len(found) != 1:
        raise SystemExit('%s: found %d times, not once' % (what, len(found)))
    return found[0]


def read(path):
    with open(path, encoding='utf-8') as f:
        return f.read()


def write(path, text):
    """a new file, also where the kit has a link: the original of the link stays as it is"""
    if os.path.islink(path):
        os.remove(path)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


def shell_clocks(dcp):
    """the names of the clocks of a shell, from the constraints inside its checkpoint: the ones it gives, and every other one that its own lines use"""
    try:
        with zipfile.ZipFile(dcp) as z:
            text = '\n'.join(z.read(n).decode('utf-8', 'replace') for n in z.namelist() if n.endswith('.xdc'))
    except (OSError, zipfile.BadZipFile) as e:
        raise SystemExit('the shell cannot be read: %s' % e)
    names = set()
    for line in text.splitlines():
        if re.match(r'\s*create_(generated_)?clock\s', line):
            named = re.search(r'\s-name\s+(\S+)', line)
            names |= {named[1].strip('{}')} if named else set(re.findall(r'\[get_(?:ports|pins)\s+([^\]\s]+)\]\s*$', line))
        elif not line.lstrip().startswith('#'):
            for some in re.findall(r'\[get_clocks\s+(\{(?:[^{}]|\{[^{}]*\})*\}|[^\]\s{]+)\]', line):
                names |= {x.strip('{}') for x in (some[1:-1] if some[0] == '{' else some).split()}
    if 'clk_main_a0' not in names:
        raise SystemExit('the names of the clocks of the shell are not where they were: clk_main_a0 is not in %s' % os.path.basename(dcp))
    return names


def main(kit, cl, files, mhz, cascade=''):
    name = os.path.basename(os.path.normpath(cl))
    scripts, constraints = os.path.join(cl, 'build', 'scripts'), os.path.join(cl, 'build', 'constraints')
    # 1
    path = os.path.join(scripts, 'synth_%s.tcl' % name)
    synth = read(path)
    block = once(synth, r'^read_xdc \[ list \\\n((?:  \$\{constraints_dir\}/\S+( \\)?\n)+)\]', 'the list of constraints in synth_%s.tcl' % name)[1]
    target = once(block, r'^  \$\{constraints_dir\}/(\S*timing\S*)', 'the timing constraints in synth_%s.tcl' % name)[1]
    xdc = read(os.path.join(files, 'cl_timing_user.xdc'))
    if not os.path.isfile(os.path.join(constraints, target)):
        raise SystemExit('%s is not in the kit' % target)
    shutil.copy(os.path.join(files, 'cl_timing_user.xdc'), os.path.join(constraints, target))
    # 2
    once(read(os.path.join(cl, 'design', name + '.sv')), r'^\s*parameter EN_DDR = 0,', 'EN_DDR = 0 in our top')
    path_ddr = os.path.join(kit, SHELL, 'constraints', 'cl_ddr_timing_aws.xdc')
    ddr = read(path_ddr)
    group = once(ddr, r'^set_clock_groups -asynchronous \\\n.*\\\n.*$', 'set_clock_groups in cl_ddr_timing_aws.xdc')
    if 'IS_DDR_PRESENT' not in group[0]:
        raise SystemExit('set_clock_groups in cl_ddr_timing_aws.xdc is not the one of the DDR')
    write(path_ddr, ddr[:group.start()] + '# set_clock_groups removed by kit_clock.py: no DDR' + ddr[group.end():])
    # 3
    clock = once(xdc, r'^create_generated_clock -name (\S+) ', 'the clock of the cores in cl_timing_user.xdc')[1]
    if clock in shell_clocks(os.path.join(kit, SHELL, 'checkpoints', 'from_aws', 'cl_bb_routed.xdma_shell.dcp')):
        raise SystemExit('the shell already has a clock called %s: ours needs another name (CLOCK of make_clock.py)' % clock)
    # 4
    check = 'source {%s}\nfnxk_check_or_stop %s {%%s}\n\n' % (os.path.join(os.path.abspath(files), 'check_crossings.tcl'), mhz)
    end = once(synth, r'^# Common footer\nsource \$\{HDK_SHELL_DIR\}/build/scripts/synth_cl_footer\.tcl', 'the end of synth_%s.tcl' % name).start()
    if once(synth, r'^synth_design ', 'synth_design').start() > end:
        raise SystemExit('synth_design comes after the end of synth_%s.tcl' % name)
    write(path, synth[:end] + check % 'after the synthesis' + synth[end:])
    path = os.path.join(scripts, 'build_level_1_cl.tcl')
    level = read(path)
    if cascade == 'cascade':
        line = once(level, r'^# (read_xdc \S+/mmcm_cascade\.xdc)$', 'mmcm_cascade.xdc in build_level_1_cl.tcl')
        level = level[:line.start()] + line[1] + level[line.end():]
    start = once(level, r'^opt_design$', 'opt_design in build_level_1_cl.tcl').start()
    if once(level, r'^link_design ', 'link_design').start() > start:
        raise SystemExit('link_design comes after opt_design')
    write(path, level[:start] + check % 'before the placement' + level[start:])
    print('constraints in %s, check after the synthesis and before the placement, set_clock_groups removed%s' % (target, ', cascade of the MMCM on' if cascade == 'cascade' else ''))


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == '--shell':
        print('\n'.join(sorted(shell_clocks(sys.argv[2]))))
        sys.exit()
    if len(sys.argv) not in (5, 6) or sys.argv[5:] not in ([], ['cascade']):
        raise SystemExit(__doc__)
    main(*sys.argv[1:])
