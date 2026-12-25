module t_b(input clk, input [3:0] a, input [1:0][3:0] m, output o); assign o = a inside {m[0], m[1], [m[0]:m[1]]}; endmodule
