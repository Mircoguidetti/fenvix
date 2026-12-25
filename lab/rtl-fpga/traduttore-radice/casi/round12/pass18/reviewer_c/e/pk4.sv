module t(input clk, input signed [4:0] a, input signed [3:0] w, output [2:0] x, output [2:0] y); assign x = 3'(a - w); assign y = 3'($signed({1'b0,a}) - w); endmodule
