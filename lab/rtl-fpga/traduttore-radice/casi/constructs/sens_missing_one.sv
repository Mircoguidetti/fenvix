module sens_missing_one(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t; always @(d or a) if (a) t = d; else t = c; always @(posedge clk) q <= t;
endmodule

