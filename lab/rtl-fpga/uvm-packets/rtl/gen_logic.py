"""Writes pk_logic with N watched cores. Usage: python3 -I gen_logic.py N > pk_logic_N.sv
One instance for each core is written out, because the converter does not take memories inside generate blocks."""
import os
import sys

n = int(sys.argv[1])
s = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pk_logic.sv')).read()
tiles = ''.join(f"""  logic [63:0] t{k}_data;  logic [81:0] t{k}_head;
  pk_tile t{k} (.clock, .reset, .on(on[{k + 2}]), .id(8'd{k + 2}), .v(tile{k}), .cycle, .max_open, .window, .finished(result & (who == 8'd{k})), .ack,
            .stop(stops[{k + 2}]), .busy(busys[{k + 2}]), .hr_addr(hr_addr[7:0]), .hr_data(t{k}_data), .hr_head(t{k}_head));
  wire [159:0] hr{k + 1} = hr{k} | (hr_agent == 8'd{k + 2} ? {{t{k}_data, 14'd0, t{k}_head}} : 160'd0);
""" for k in range(n))
for mark, text in (("parameter int TILES = 0", f"parameter int TILES = {n}"),
                   ("  //PORTS\n", ''.join(f"  input  logic [$bits(tile_tl_t)-1:0] tile{k},\n" for k in range(n))),
                   ("  //TILES (gen_logic.py writes one instance for each core here)\n", tiles)):
    assert s.count(mark) == 1, mark
    s = s.replace(mark, text)
print(s.replace('hr_last', f'hr{n}'), end='')
