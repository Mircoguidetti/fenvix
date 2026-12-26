module c #(parameter logic [3:0] M = 4'b1xx0)(input [3:0] a, output y, z); assign y = a ==? M; assign z = a !=? M; endmodule
module t_wpar(input clk, input [3:0] a, output [3:0] o); c u(a, o[0], o[1]); c #(4'bx01x) v(a, o[2], o[3]); endmodule
