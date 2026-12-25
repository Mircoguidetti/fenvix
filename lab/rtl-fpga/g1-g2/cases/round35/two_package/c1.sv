package lib_pkg;
  localparam logic [7:0] INC = 8'd3;
endpackage
module c1(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + d + lib_pkg::INC;
endmodule
