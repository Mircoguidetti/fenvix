// A parameter without a type made of pieces put side by side, one of them a system function that gives an `int` (32 bits, IEEE 1800 20.6-20.9): the value has 40 bits, Verilator (and the netlist) keep 32 and lose 8'hA5
module t1 #(parameter int DEPTH = 256)(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  localparam HDR = {8'hA5, $clog2(DEPTH)};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
module t2(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  localparam HDR = {8'hA5, $bits(a)};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
module t3(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  localparam logic [15:0] LANES = 16'h00f3; localparam HDR = {8'hA5, $countones(LANES)};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
module t4(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  localparam HDR = {8'hA5, $size(a)};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
module t5(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  function automatic int f(input logic [7:0] x); return x + 1; endfunction localparam HDR = {8'hA5, f(8'd3)};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
module t6(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  localparam HDR = {8'hA5, int'(8'd3)};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
module t7 #(parameter logic [15:0] DEPTH = 256)(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  localparam HDR = {8'hA5, $clog2(DEPTH)};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
module t8 #(parameter DEPTH = 256)(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  localparam HDR = {8'hA5, $clog2(DEPTH)};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
module t9(input [7:0] a, output [39:0] y, output [7:0] tag, output bad);
  localparam int AW = 5; localparam HDR = {8'hA5, AW};
  assign y = HDR ^ a; assign tag = HDR >> 32; assign bad = tag != 8'hA5; endmodule
