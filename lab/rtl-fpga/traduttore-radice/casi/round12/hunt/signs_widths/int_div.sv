// 16-bit elements of an array: the C++ of Verilator gives them the type int
module int_div(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] q, output [31:0] r, output lt);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ({16'b0, m[0]} - {16'b0, m[1]}) / {16'b0, m[2]};
  assign r = ({16'b0, m[0]} - {16'b0, m[1]}) % {16'b0, m[2]};
  assign lt = ({16'b0, m[0]} - {16'b0, m[1]}) < {16'b0, m[2]};
endmodule
