module unique_if_comb_default(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  logic [7:0] t; always_comb begin t = 0; unique if (a) t = d; else if (b) t = c; end always @(posedge clk) q <= t;
endmodule
