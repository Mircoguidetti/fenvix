module t #(parameter W=4)(input clk, input [W-1:0] a, output [W:0] y); assign y = {{(W-4){1'b0}}, 1'b1, a}; endmodule
