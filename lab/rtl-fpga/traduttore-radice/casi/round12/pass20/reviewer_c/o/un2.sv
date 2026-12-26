module i #(parameter P = 1)(output [15:0] v); assign v = P; endmodule
module t_un2(input clk, input a, output [15:0] o); i #(8'd200 + 8'd100) x(o); endmodule
