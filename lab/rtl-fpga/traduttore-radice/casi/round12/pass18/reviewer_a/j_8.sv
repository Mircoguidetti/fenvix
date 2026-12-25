module t_n8(input clk, input signed [7:0] a, output logic z); assign z = a inside {8'hf0, 0}; endmodule
