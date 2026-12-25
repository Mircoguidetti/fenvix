module pw #(parameter W=64)(input [W-1:0] b, input [5:0] e, output [W-1:0] y); assign y = b**e; endmodule
module t(input clk, input [5:0] n, output [63:0] y); pw u(.b(64'd2),.e(n),.y(y)); endmodule
