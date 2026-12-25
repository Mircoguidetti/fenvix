module t(input clk, input [7:0] a, b, output [142:0] y); wire [127:0] x = 128'h1_0000_0000 ~^ 128'(a >= b); assign y = {x, 15'h0}; endmodule
