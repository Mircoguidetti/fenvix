"""Writes the Verilog of the chip that is converted: Parendi's TestHarness with the 64 KiB memory and the mmio responder inside.

Usage: python3 -I harness.py DEMO CONFIG OUT      (DEMO: clone of parendi-paperspace-demo at the pinned commit)

FnxTop contains TestHarness. Every change is an exact replacement that stops if the expected text is not there once:
  SimRAMLoadHex.sv          new text: 8,192 words of 64 bits, no $readmemh, a load port used while the chip is in reset
  SimMMIOToHostSnooper.sv   new text: no prints and no $finish; test_done, test_value, mmio_unexpected come out
  SimTLRAM*, SimTLMemGen*, TestHarness   only the wires that bring those signals to the top
  asynchronous resets       made synchronous (as lr10-fnxir/prepara.sh)
  plusarg_reader*           output fixed at its default
Inputs of FnxTop: clock, reset, load_en, load_addr, load_data. Outputs: OUTPUTS below.
"""
import glob
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from prepare_original import BUS, read, replace_once, write  # noqa: E402

LOAD = (('load_en', 1), ('load_addr', 13), ('load_data', 64))
RESULT = (('test_done', 1), ('test_value', 64), ('mmio_unexpected', 1))
OUTPUTS = [(n, w) for n, _wire, w in BUS] + list(RESULT)

# one line per byte: the converter refuses a loop index inside the word (its check H6-bis)
_WRITES = ''.join(f'    if (write_mask[{i}]) storage[write_addr][{8 * i + 7}:{8 * i}] <= write_data[{8 * i + 7}:{8 * i}];\n' for i in range(8))
RAM = '''// Memory of the harness inside the engine: same reads and byte writes as Parendi's SimRAMLoadHex.sv, plus the load port.
module SimRAMLoadHex #(parameter SIZE = 8192, parameter BITS = 8, parameter LANES = 8, parameter ADDR_BITS = $clog2(SIZE)) (
  input  wire [ADDR_BITS-1:0] addr,
  input  wire [BITS*LANES-1:0] wdata,
  input  wire [LANES-1:0] wstrb,
  input  wire wen, ren, clock, reset,
  input  wire load_en,
  input  wire [12:0] load_addr,
  input  wire [63:0] load_data,
  output wire [BITS*LANES-1:0] rdata
);
  logic [BITS*LANES-1:0] storage [0:SIZE-1];
  logic [ADDR_BITS-1:0] addr_q;
  wire [ADDR_BITS-1:0] write_addr = load_en ? load_addr : addr;
  wire [BITS*LANES-1:0] write_data = load_en ? load_data : wdata;
  wire [LANES-1:0] write_mask = load_en ? {LANES{1'b1}} : wen ? wstrb : {LANES{1'b0}};
  always_ff @(posedge clock) begin
WRITES    if (ren) addr_q <= addr;
  end
  assign rdata = storage[addr_q];
endmodule
'''.replace('WRITES', _WRITES)

SNOOPER = '''// Responder of the mmio bus inside the engine: the registers of Parendi's SimMMIOToHostSnooper.sv; the two conditions under
// which it prints are outputs. test_done is high in the cycle in which the original prints "Test passed" (value 1) or "failed".
module SimMMIOToHostSnooper #(parameter SIZE = 8192, parameter BITS = 8, parameter LANES = 8, parameter OFFSET = 'h0,
                              parameter ADDR_BITS = $clog2(SIZE)) (
  input  wire [ADDR_BITS-1:0] addr,
  input  wire [BITS*LANES-1:0] wdata,
  input  wire [LANES-1:0] wstrb,
  input  wire wen, ren, clock, reset,
  output wire test_done,
  output wire [63:0] test_value,
  output wire mmio_unexpected,
  output wire [BITS*LANES-1:0] rdata
);
  logic [ADDR_BITS-1:0] addr_q;
  logic wen_q;
  logic [LANES-1:0] wstrb_q;
  logic [BITS*LANES-1:0] wdata_q;
  assign rdata = 0;
  always_ff @(posedge clock) begin
    if (reset) begin
      wen_q <= 0;
      wstrb_q <= 0;
    end else if (wen) begin
      addr_q <= addr;
      wen_q <= wen;
      wstrb_q <= wstrb;
      wdata_q <= wdata;
    end
  end
  assign test_done = wen_q && wstrb_q[3:0] == 4'b1111 && addr_q == OFFSET;
  assign test_value = wdata_q;
  assign mmio_unexpected = wen_q && wstrb_q != 0 && !test_done;
endmodule
'''

PLUSARG = '''module NAME #(parameter FORMAT = "borked=%d", parameter integer WIDTH = 1, parameter [WIDTH-1:0] DEFAULT = 0)
  (output [WIDTH-1:0] out);
  assign out = DEFAULT;
endmodule
'''


def ports(direction, signals):
    return ''.join(f'  {direction} {f"[{w - 1}:0] " if w > 1 else ""}{n},\n' for n, w in signals)


def through(out, module, instance, direction, signals):
    """brings `signals` through `module` from (or to) its child `instance`: same names at every level."""
    path = os.path.join(out, module + '.sv')
    text = replace_once(read(path), f'module {module}(\n', f'module {module}(\n{ports(direction, signals)}', module)
    lines = text.split('\n')
    start = [i for i, x in enumerate(lines) if x.split('//')[0].rstrip().endswith(f' {instance} (')]
    if len(start) != 1:
        raise SystemExit(f'{module}: instance {instance} found {len(start)} times')
    lines[start[0]] += '\n' + ',\n'.join(f'    .{n}({n})' for n, _w in signals) + ','
    write(path, '\n'.join(lines))


def main(demo, config, out):
    source = os.path.join(demo, 'workloads', 'src', 'rocket', config)
    os.makedirs(out)
    synchronous = 0
    for f in glob.glob(os.path.join(source, '*.sv')) + glob.glob(os.path.join(source, '*.top.mems.v')):
        text = read(f)
        fixed = text.replace('always @(posedge clock or posedge reset)', 'always @(posedge clock)')
        synchronous += fixed != text
        if 'posedge reset' in fixed:
            raise SystemExit(f'{f}: an asynchronous reset in another form')
        write(os.path.join(out, os.path.basename(f)), fixed)
    if synchronous != 3:
        raise SystemExit(f'files with an asynchronous reset: {synchronous}, expected 3')
    write(os.path.join(out, 'SimRAMLoadHex.sv'), RAM)
    write(os.path.join(out, 'SimMMIOToHostSnooper.sv'), SNOOPER)
    for name in ('plusarg_reader', 'plusarg_reader_TestHarness_UNIQUIFIED'):
        write(os.path.join(out, name + '.sv'), PLUSARG.replace('NAME', name))
    ram = os.path.join(out, 'SimTLRAM.sv')
    write(ram, replace_once(read(ram), '    .SIZE(16384),\n', '    .SIZE(8192),\n', 'memory size'))
    through(out, 'SimTLRAM', 'mem', 'input', LOAD)
    through(out, 'SimTLMemGen', 'srams', 'input', LOAD)
    through(out, 'TestHarness', 'mem', 'input', LOAD)
    through(out, 'SimTLRAM_1', 'mem', 'output', RESULT)
    through(out, 'SimTLMemGen_1', 'srams', 'output', RESULT)
    through(out, 'TestHarness', 'mmio', 'output', RESULT)
    top = os.path.join(out, 'TestHarness.sv')
    text = replace_once(read(top), 'module TestHarness(\n', 'module TestHarness(\n' + ports('output', [(n, w) for n, _x, w in BUS]), 'TestHarness')
    assigns = ''.join(f'  assign {n} = {wire};\n' for n, wire, _w in BUS)
    write(top, replace_once(text, '  assign io_success = 1\'h0;', assigns + '  assign io_success = 1\'h0;', 'end of TestHarness'))
    names = ['clock', 'reset'] + [n for n, _w in list(LOAD) + OUTPUTS]
    write(os.path.join(out, 'fnx_top.sv'),
          'module FnxTop(\n  input clock,\n  input reset,\n' + (ports('input', LOAD) + ports('output', OUTPUTS)).rstrip(',\n') + '\n);\n'
          '  TestHarness harness (\n' + ',\n'.join(f'    .{n}({n})' for n in names) + ',\n    .io_success()\n  );\nendmodule\n')


if __name__ == '__main__':
    main(*sys.argv[1:])
