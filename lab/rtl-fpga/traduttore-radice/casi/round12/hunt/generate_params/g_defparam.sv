module dp #(parameter K = 1, parameter [3:0] M = 4'hf)(input [7:0] a, output [7:0] y); assign y = (a + K) ^ M; endmodule
module g_defparam(input clk, input [7:0] a, output [7:0] y, z, w); dp u(a, y); defparam u.K = -2; dp #(.M(20)) v(a, z); dp #(8'shff) x(a, w); endmodule
