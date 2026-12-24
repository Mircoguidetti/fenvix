module ub2_c(input clk, input [4:0] x, output [39:0] o);
  reg [39:0] r; always @(posedge clk) r <= 4'd2 ** {1'b1, x}; assign o = r;
endmodule
module ub2(input clk, input a, input b, input [4:0] x, output reg r, output [39:0] w);
  wire z = a ? b : 1'bz;
  always @(posedge clk) r <= (z === 1'bz);
  ub2_c u(clk, x, w);
endmodule
