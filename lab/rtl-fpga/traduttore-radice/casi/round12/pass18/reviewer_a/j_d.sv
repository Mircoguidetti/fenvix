module t_nd(input clk, input [7:0] a, output logic z); assign z = a inside {8'hf0, [0:3], -1}; endmodule
