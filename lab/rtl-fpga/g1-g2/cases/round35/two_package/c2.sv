package lib_pkg;
  localparam logic [7:0] INC = 8'd6;
endpackage
module c2(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + d + lib_pkg::INC;
endmodule
