module m(input [15:0] i, output [15:0] o); assign o = i; endmodule module t(input clk, input [7:0] a, input s, output [15:0] x, y); m u(.i({<<{a}}), .o(x)); assign y = s ? {<<{a}} : 16'd0; endmodule
