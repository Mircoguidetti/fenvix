module async_set_reset(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg t; always @(posedge clk or posedge rst or posedge b) if (rst) t <= 0; else if (b) t <= 1; else t <= a; always @(posedge clk) q <= t;
endmodule

