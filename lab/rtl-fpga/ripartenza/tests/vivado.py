#!/usr/bin/env python3
"""A fake Vivado: the real Tcl interpreter runs the real base.tcl and rifai.tcl; the commands of Vivado are checked for their options and for the order
(a routed design before the shell, a shell before the piece...). It places nothing: it proves the script, not the result.
$FAKE_VIVADO: words among  refuse1 (first zone refused), refuseall, nobit (write_bitstream fails), redo (rifai fails), hang."""
import os
import sys
import time
import tkinter

a = sys.argv[1:]
script, args = a[a.index('-source') + 1], a[a.index('-tclargs') + 1:] if '-tclargs' in a else []
mode = os.environ.get('FAKE_VIVADO', '').split()
if 'hang' in mode:
    time.sleep(100)
t = tkinter.Tcl()
st = {'open': None, 'zones': 0, 'cell': False, 'rm': False, 'placed': False, 'routed': False, 'pb': False, 'y': 0, 'read': False}
OPTIONS = {'synth_design': '-top -part -flatten_hierarchy -mode', 'write_checkpoint': '-force', 'read_checkpoint': '-cell', 'create_clock': '-period', 'resize_pblock': '-add',
           'get_sites': '-of_objects -filter', 'place_design': '-directive -unplace', 'route_design': '-directive', 'report_route_status': '-boolean_check -file',
           'report_utilization': '-pblocks -file', 'report_timing_summary': '-file', 'report_drc': '-file', 'write_abstract_shell': '-force -cell', 'write_bitstream': '-force -cell', 'version': '-short'}


def need(ok, why):
    if not ok:
        raise tkinter.TclError('ERROR: ' + why)


def cmd(name, *v):
    bad = [x for x in v if x.startswith('-') and x not in OPTIONS.get(name, '').split()]
    need(not bad, f'{name}: unknown option {bad}')
    opt = lambda k: v[v.index(k) + 1]
    if name == 'read_verilog':
        need(os.path.isfile(v[0]), 'no file ' + v[0]); st['read'] = True
    elif name == 'synth_design':
        need(st['read'] and st['open'] is None, 'synth_design out of place'); st['open'] = 'synth'
    elif name in ('close_design', 'close_project'):
        st['open'] = None; st['read'] = False
    elif name in ('write_checkpoint', 'write_abstract_shell', 'write_bitstream'):
        need(st['open'], 'no design open')
        if name != 'write_checkpoint':
            need(st['routed'] and opt('-cell') == 'p', name + ' before the end of route_design')
        need(name != 'write_bitstream' or 'nobit' not in mode, '[DRC] no bitstream today')
        open(v[-1], 'w').write(name)
    elif name == 'open_checkpoint':
        need(os.path.isfile(v[0]) and st['open'] is None, 'no checkpoint ' + v[0]); st['open'] = v[0]
        st['cell'] = v[0] == 'guscio.dcp'
        st['pb'] = st['cell']
    elif name == 'read_checkpoint':
        need(st['cell'] and os.path.isfile(v[-1]), 'read_checkpoint out of place'); st['rm'] = True
    elif name == 'set_property':
        st['cell'] |= v[0] == 'HD.RECONFIGURABLE'
    elif name == 'create_pblock':
        need(not st['pb'], 'pblock pb exists'); st['pb'] = True; st['y'] = 0; st['zones'] += 1
    elif name == 'delete_pblocks':
        st['pb'] = False
    elif name == 'resize_pblock':
        need(st['pb'], 'no pblock'); st['y'] += 1
    elif name == 'get_sites':
        return ' '.join(['S'] * (2600 * st['y']))
    elif name == 'opt_design':
        need(st['rm'] and st['pb'], 'opt_design without the piece or its area')
    elif name == 'place_design' and '-unplace' not in v:
        need(st['rm'] and st['pb'], 'place_design out of place')
        need('refuseall' not in mode and not ('refuse1' in mode and st['zones'] == 1), '[DRC HDPR-1] zone refused\nsecond line')
        st['placed'] = True
    elif name == 'route_design':
        need(st['placed'], 'route_design out of place'); st['routed'] = True
    elif name.startswith('report_'):
        need(st['open'], 'no design open')
        if name == 'report_route_status' and '-boolean_check' in v:
            return str(int(st['routed']))
        open(opt('-file'), 'w').write({'report_route_status': '        # of nets with routing errors.......... :          0 :\n',
                                       'report_timing_summary': '| Design Timing Summary\n    WNS(ns)      TNS(ns)\n    -------  -----\n     61.250        0.000       0    100\n',
                                       'report_utilization': '| CLB LUTs | 25000 | 0 | 0 | 41600 | 60.1 |\n'}.get(name, 'x\n'))
    elif name == 'version':
        return '2025.2'
    return v[0] if v and name.startswith('get_') else ''


def answer(name, *v):                                                         # tkinter loses the text of an error: it goes back as an answer, and Tcl raises it
    try:
        return 'A' + str(cmd(name, *v))
    except tkinter.TclError as e:
        return 'E' + str(e)


for c in (*OPTIONS, *'read_verilog close_design close_project open_checkpoint set_property set_param create_pblock delete_pblocks add_cells_to_pblock get_cells get_ports get_pblocks get_drc_checks opt_design'.split()):
    t.createcommand('py_' + c, lambda *v, c=c: answer(c, *map(str, v)))
    t.eval('proc %s {args} { set r [py_%s {*}$args]; if {[string index $r 0] eq "E"} { error [string range $r 1 end] }; return [string range $r 1 end] }' % (c, c))
t.createcommand('puts', lambda s: print(s, flush=True))
t.createcommand('flush', lambda s: None)
t.setvar('argv', args)
if script == 'rifai.tcl' and 'redo' in mode:
    print('ERROR: [Common 17-1] the piece cannot be made today'); sys.exit(1)
try:
    t.eval('source ' + script)
except tkinter.TclError as e:
    print(e if 'ERROR' in str(e) else f'ERROR: {e}'); sys.exit(1)
