module t_g9(input clk, input [7:0] a, output [7:0] y);
  ssub #(3) u(.a(2'd2), .c(clk), .y(y));
endmodule
module ssub #(parameter W=1)(input [1:0] a, input c, output reg [7:0] y = 9); always @(a) y = a + W; endmodule
