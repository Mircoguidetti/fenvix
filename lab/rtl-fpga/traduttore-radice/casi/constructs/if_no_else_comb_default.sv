module if_no_else_comb_default(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t; always_comb begin t = 0; if (a) if (b) t = d; else t = c; end always @(posedge clk) q <= t;
endmodule

