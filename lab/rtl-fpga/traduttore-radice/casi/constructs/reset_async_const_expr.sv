module reset_async_const_expr(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t; always @(posedge clk or posedge rst) if (rst) t <= 8'd3 + 8'd4; else t <= d; always @(posedge clk) q <= t;
endmodule

