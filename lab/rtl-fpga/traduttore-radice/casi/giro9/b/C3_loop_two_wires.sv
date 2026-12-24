// set/hold latch written with two wires
module C3(input clk, input set, input keep, output [1:0] o, output reg [3:0] q);
  wire held, loop;
  assign loop = keep & held;
  assign held = set | loop;
  assign o = {held, loop};
  always @(posedge clk) if (held) q <= q + 1;
endmodule
// the same with the two lines swapped
module C3b(input clk, input set, input keep, output [1:0] o, output reg [3:0] q);
  wire held, loop;
  assign held = set | loop;
  assign loop = keep & held;
  assign o = {held, loop};
  always @(posedge clk) if (held) q <= q + 1;
endmodule
// hold through a latch enable: two always_latch
module C3c(input clk, input s, input h, input d, output reg a, output reg b);
  always @* if (s) a = d; else if (h) a = b;
  always @* b = a;
endmodule
module C3d(input clk, input open, input d, output m, output k, output reg [3:0] q);
  wire hold = ~open;
  assign m = open ? d : k;   // transparent latch as a multiplexer and a buffer
  assign k = m;
  always @(posedge clk) q <= {q[2:0], k};
endmodule
