module let_expr(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  let mx(x, y) = x > y ? x : y; always @(posedge clk) q <= mx(d, c);
endmodule

