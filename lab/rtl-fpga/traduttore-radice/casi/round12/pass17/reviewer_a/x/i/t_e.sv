module t_e(input clk, input [79:0] a, input [79:0] m [3], output logic o); assign o = !(a inside {m}); endmodule
