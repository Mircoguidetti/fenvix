"""Writes the faulty copy of the chip: seven faults, chosen at run time with +FAULT=n (0 = none, must behave like the good chip).

Usage: python3 -I faults.py SRC_DIR     (SRC_DIR prepared by prepare.sh; edited in place)
1 a ReleaseAck to core 1 is lost            2 the L2 gives write permission to a reader while others hold a copy
3 one bit of one L2 data row reads flipped  4 one bit of the result core 1 sends on mmio is flipped
5 core 1 never leaves reset                 6 a ReleaseAck to core 1 declares the wrong size (harmless to the program)
7 the L2 forgets that blocks 0x80010000-0x80011fff were written, and loses them when it needs the room
The end of the run prints how many times the fault acted.
Every edit must match exactly once.
"""
import glob
import re
import sys

src = sys.argv[1]


def edit(path, pattern, new):
    text = open(path).read()
    out, n = re.subn(pattern, new, text, flags=re.S | re.M)
    if n != 1:
        sys.exit(f'{path}: {n} matches for {pattern[:60]}')
    open(path, 'w').write(out)


open(f'{src}/fnx_fault_pkg.sv', 'w').write(
    'package fnx_fault_pkg;\n  int sel = 0;\n  int nth = 20;\n  int hits = 0;\nendpackage\n')
top = f'{src}/DigitalTop.sv'
t = '_tile_prci_domain_1_auto_tl_master_clock_xing_out_'
s = open(top).read()
inst = re.search(r'^  TilePRCIDomain tile_prci_domain_1 \(.*?^  \);', s, re.S | re.M)
nets = dict(re.findall(r'^\s*\.(\w+)\s*\(([^()]*)\)', inst.group(0), re.M))
p = 'auto_tl_master_clock_xing_out_'
dv, dop, drdy = nets[p + 'd_valid'], nets[p + 'd_bits_opcode'], nets[p + 'd_ready']
dsz = nets[p + 'd_bits_size']
rst, clk = nets['auto_tap_clock_in_reset'], nets['auto_tap_clock_in_clock']
body = inst.group(0)
body, n1 = re.subn(rf'(\.{p}d_valid\s*)\({dv}\)', r'\1(fnx_d_valid)', body)
body, n3 = re.subn(rf'(\.{p}d_bits_size\s*)\({dsz}\)', r'\1(fnx_d_size)', body)
body, n2 = re.subn(rf'(\.auto_tap_clock_in_reset\s*)\({rst}\)', rf'\1({rst} | (fnx_fault_pkg::sel == 5))', body)
if (n1, n2, n3) != (1, 1, 1):
    sys.exit(f'tile 1 edits: {n1} {n2} {n3}')
extra = f'''  // fault 1: the nth ReleaseAck to core 1 is taken from the network (the core is ready for it) and never delivered
  int fnx_acks = 0;
  wire fnx_ack = {dv} & ({dop} == 3'd6);
  wire fnx_drop = (fnx_fault_pkg::sel == 1) & fnx_ack & (fnx_acks == fnx_fault_pkg::nth);
  wire fnx_d_valid = {dv} & ~fnx_drop;
  // fault 6: the nth ReleaseAck to core 1 arrives with another size
  wire fnx_resize = (fnx_fault_pkg::sel == 6) & fnx_ack & (fnx_acks == fnx_fault_pkg::nth);
  wire [3:0] fnx_d_size = {dsz} ^ {{3'h0, fnx_resize}};
  always @(posedge {clk}) if (fnx_ack & {drdy}) begin
    fnx_acks <= fnx_acks + 1;
    if (fnx_drop | fnx_resize) fnx_fault_pkg::hits <= fnx_fault_pkg::hits + 1;
  end
'''
s = s[:inst.start()] + extra + body + s[inst.end():]
# fault 5 counts once
count5 = '  initial #1 if (fnx_fault_pkg::sel == 5) fnx_fault_pkg::hits = 1;\n'
# fault 4: core 1 writes its result at 0x60000000 + 8 + 8*1
s, n = re.subn(r'\(mmio_tl_0_a_bits_data\)', '(fnx_mmio_data)', s)
if n != 1:
    sys.exit(f'mmio data: {n}')
s = s.replace(extra, extra + count5 + '''  wire [63:0] fnx_mmio_data;
  assign mmio_tl_0_a_bits_data = fnx_mmio_data ^ {63'h0, (fnx_fault_pkg::sel == 4) & (mmio_tl_0_a_bits_address == 31'h60000010)};
  always @(posedge clock) if (fnx_fault_pkg::sel == 4 && mmio_tl_0_a_valid && mmio_tl_0_a_ready && mmio_tl_0_a_bits_address == 31'h60000010)
    fnx_fault_pkg::hits <= fnx_fault_pkg::hits + 1;
''')
open(top, 'w').write(s)
# fault 2: a request to read (NtoB) is answered as a request to write (NtoT)
edit(f'{src}/MSHR.sv', r"(assign io_schedule_bits_d_bits_param = .*?request_param == 3'h0 \? \{2'h0, )(req_acquire & \(.*?gotT\))\}",
     r'\1(\2) | (fnx_fault_pkg::sel == 2)}')
# fault 7: a block given back with data is not marked as written
edit(f'{src}/MSHR.sv', r"(wire +_io_schedule_bits_dir_bits_data_WIRE_dirty = ~bad_grant & \(request_prio_2 \? meta_dirty \| )request_opcode\[0\]",
     r"\1(request_opcode[0] & ~((fnx_fault_pkg::sel == 7) & (request_tag == 4'd8)))")
edit(f'{src}/MSHR.sv', r'^endmodule', '''  always @(posedge clock) if (io_schedule_ready) begin
    if (fnx_fault_pkg::sel == 2 && _io_schedule_bits_d_valid_output && request_prio_0 && req_acquire && request_param == 3'h0)
      fnx_fault_pkg::hits <= fnx_fault_pkg::hits + 1;
    if (fnx_fault_pkg::sel == 7 && _io_schedule_bits_dir_valid_output && request_prio_2 && request_opcode[0] && request_tag == 4'd8)
      fnx_fault_pkg::hits <= fnx_fault_pkg::hits + 1;
  end
endmodule''')
# fault 3: one row of the L2 data arrays
mems = glob.glob(f'{src}/*top.mems.v')[0]
edit(mems, r'(module split_cc_banks_0_ext\(.*?)assign RW0_rdata = ram_RW_0_r_data;',
     r'''\1wire fnx_flip = (fnx_fault_pkg::sel == 3) & (ram_RW_0_r_addr == 11'd700);
  assign RW0_rdata = ram_RW_0_r_data ^ {58'h0, fnx_flip, 5'h0};
  always @(posedge RW0_clk) if (fnx_flip & ram_RW_0_r_en) fnx_fault_pkg::hits <= fnx_fault_pkg::hits + 1;''')
print('faults written: 7')
