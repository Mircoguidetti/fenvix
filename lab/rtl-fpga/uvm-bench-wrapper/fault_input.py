"""The seven faults of ../uvm-reference-bench/faults.py, chosen by an input of the chip instead of a package variable.

Usage: python3 -I fault_input.py SRC_DIR [counter]     (SRC_DIR: the chip before expose_tiles.py; edited in place)
The converter refuses the original: a net used before its declaration, a package variable written by the bench, a counter
written in `always` and in `initial #1`. Here the choice is the input fault_sel (3 bits), carried down to the modules that
need it; genera.py refuses names that start with fnx_, so there are none in the chip.
The response to hit is always the 21st (nth = 20, the default of the bench). With `counter` the chip also counts in
fnx_fault_pkg::hits how many times the fault acted, as the original does: only for the comparison with its saved results,
that copy is not converted. Every edit must match exactly once.
"""
import glob
import re
import sys

src, counter = sys.argv[1], sys.argv[2:] == ['counter']
if sys.argv[2:] not in ([], ['counter']):
    sys.exit(__doc__)
mems = glob.glob(f'{src}/*top.mems.v')[0]


def edit(path, pattern, new, times=1):
    text = open(path).read()
    out, n = re.subn(pattern, new, text, flags=re.S | re.M)
    if n != times:
        sys.exit(f'{path}: {n} matches for {pattern[:60]}, expected {times}')
    open(path, 'w').write(out)


def count(clock, condition):
    return f'  always @(posedge {clock}) if ({condition}) fnx_fault_pkg::hits <= fnx_fault_pkg::hits + 1;\n' if counter else ''


# the input goes down from DigitalTop; FnxTop gets it from involucro.py, that reads the ports of DigitalTop
DOWN = {        # module: (its file, {module it instantiates: how many times})
    'DigitalTop': ('DigitalTop.sv', {'CoherenceManagerWrapper': 1}),
    'CoherenceManagerWrapper': ('CoherenceManagerWrapper.sv', {'InclusiveCache': 1}),
    'InclusiveCache': ('InclusiveCache.sv', {'InclusiveCacheBankScheduler': 1}),
    'InclusiveCacheBankScheduler': ('InclusiveCacheBankScheduler.sv', {'MSHR': 7, 'BankedStore': 1}),
    'BankedStore': ('BankedStore.sv', {f'cc_banks_{k}': 1 for k in range(4)}),
    **{f'cc_banks_{k}': (f'cc_banks_{k}.sv', {'cc_banks_0_ext': 1}) for k in range(4)},
    'cc_banks_0_ext': (None, {'split_cc_banks_0_ext': 1}),
    'split_cc_banks_0_ext': (None, {}),
    'MSHR': ('MSHR.sv', {}),
}
for module, (name, inside) in DOWN.items():
    path = f'{src}/{name}' if name else mems
    edit(path, rf'^module {module}\((?=[^)]*?\b(?:input|output)\b)', f'module {module}(\n  input [2:0] fault_sel,')
    for child, times in inside.items():
        edit(path, rf'^  {child} (\w+) \(', rf'  {child} \1 (\n    .fault_sel(fault_sel),', times)

top = f'{src}/DigitalTop.sv'
s = open(top).read()
inst = re.search(r'^  TilePRCIDomain tile_prci_domain_1 \(.*?^  \);', s, re.S | re.M)
nets = dict(re.findall(r'^\s*\.(\w+)\s*\(([^()]*)\)', inst.group(0), re.M))
p = 'auto_tl_master_clock_xing_out_'
dv, dop, drdy, dsz = (nets[p + x] for x in ('d_valid', 'd_bits_opcode', 'd_ready', 'd_bits_size'))
rst, clk = nets['auto_tap_clock_in_reset'], nets['auto_tap_clock_in_clock']
body = inst.group(0)
for port, old, new in ((p + 'd_valid', dv, 'flt_d_valid'), (p + 'd_bits_size', dsz, 'flt_d_size'),
                       ('auto_tap_clock_in_reset', rst, f"{rst} | (fault_sel == 3'd5)")):
    body, n = re.subn(rf'(\.{port}\s*)\({old}\)', rf'\1({new})', body)
    if n != 1:
        sys.exit(f'tile 1, {port}: {n}')
s = s[:inst.start()] + body + s[inst.end():]
s, n = re.subn(r'\(mmio_tl_0_a_bits_data\)', '(flt_mmio_data)', s)
if n != 1:
    sys.exit(f'mmio data: {n}')
s, n = re.subn(r'^(module DigitalTop\(.*?^\);)', r'''\1
  wire        flt_d_valid;
  wire [3:0]  flt_d_size;
  wire [63:0] flt_mmio_data;''', s, flags=re.S | re.M)
if n != 1:
    sys.exit(f'end of the ports of DigitalTop: {n}')
result = "mmio_tl_0_a_bits_address == 31'h60000010"
s, n = re.subn(r'^endmodule', lambda _m: f'''  // fault 1: the 21st ReleaseAck to core 1 is taken from the network (the core is ready for it) and never delivered
  // fault 6: the 21st ReleaseAck to core 1 arrives with another size
  reg  [31:0] flt_acks;
  wire flt_ack = {dv} & ({dop} == 3'd6);
  wire flt_drop = (fault_sel == 3'd1) & flt_ack & (flt_acks == 32'd20);
  wire flt_resize = (fault_sel == 3'd6) & flt_ack & (flt_acks == 32'd20);
  assign flt_d_valid = {dv} & ~flt_drop;
  assign flt_d_size = {dsz} ^ {{3'h0, flt_resize}};
  always @(posedge {clk})
    if ({rst}) flt_acks <= 32'd0;
    else if (flt_ack & {drdy}) flt_acks <= flt_acks + 32'd1;
  // fault 4: core 1 writes its result at 0x60000000 + 8 + 8*1
  assign mmio_tl_0_a_bits_data = flt_mmio_data ^ {{63'h0, (fault_sel == 3'd4) & ({result})}};
''' + count(clk, f'flt_ack & {drdy} & (flt_drop | flt_resize)')
    + count('clock', f'fault_sel == 4 && mmio_tl_0_a_valid && mmio_tl_0_a_ready && {result}')
    # fault 5 counts once
    + ('  initial #1 if (fault_sel == 5) fnx_fault_pkg::hits = 1;\n' if counter else '') + 'endmodule', s, flags=re.M)
if n != 1:
    sys.exit(f'endmodule of DigitalTop: {n}')
open(top, 'w').write(s)

mshr = f'{src}/MSHR.sv'
# fault 2: a request to read (NtoB) is answered as a request to write (NtoT)
edit(mshr, r"(assign io_schedule_bits_d_bits_param = .*?request_param == 3'h0 \? \{2'h0, )(req_acquire & \(.*?gotT\))\}",
     r"\1(\2) | (fault_sel == 3'd2)}")
# fault 7: a block given back with data is not marked as written
edit(mshr, r"(wire +_io_schedule_bits_dir_bits_data_WIRE_dirty = ~bad_grant & \(request_prio_2 \? meta_dirty \| )request_opcode\[0\]",
     r"\1(request_opcode[0] & ~((fault_sel == 3'd7) & (request_tag == 4'd8)))")
if counter:
    edit(mshr, r'^endmodule', count('clock', "io_schedule_ready && fault_sel == 2 && _io_schedule_bits_d_valid_output && request_prio_0 && req_acquire && request_param == 3'h0")
         + count('clock', "io_schedule_ready && fault_sel == 7 && _io_schedule_bits_dir_valid_output && request_prio_2 && request_opcode[0] && request_tag == 4'd8")
         + 'endmodule')
# fault 3: one bit of one row of the L2 data arrays reads flipped
edit(mems, r'(module split_cc_banks_0_ext\(.*?)assign RW0_rdata = ram_RW_0_r_data;', lambda m: m.group(1) + '''wire flt_flip = (fault_sel == 3'd3) & (ram_RW_0_r_addr == 11'd700);
  assign RW0_rdata = ram_RW_0_r_data ^ {58'h0, flt_flip, 5'h0};
''' + count('RW0_clk', 'flt_flip & ram_RW_0_r_en'))
print('faults written: 7, chosen by the input fault_sel' + (', with the counter' if counter else ''))
