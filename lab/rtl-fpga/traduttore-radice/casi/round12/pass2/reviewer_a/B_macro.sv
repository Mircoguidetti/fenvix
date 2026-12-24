`define SENS p or q
module B_macro(input clk, input [3:0] p, input q, output reg [3:0] y, output reg [3:0] z);
  always @(`SENS) if (q) y = p; else y = ~p;
  localparam W = 1;
  always @(p) z = p + W;
endmodule
