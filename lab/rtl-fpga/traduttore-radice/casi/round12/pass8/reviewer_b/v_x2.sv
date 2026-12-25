module t(input clk, input [7:0] a, b, input [127:0] m, output [142:0] y); wire [127:0] x = ~(m ^ 128'(a >= b)); assign y = {x, 15'h0}; endmodule
