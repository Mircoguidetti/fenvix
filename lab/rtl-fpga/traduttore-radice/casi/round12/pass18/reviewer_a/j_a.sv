module t_na(input clk, input signed [7:0] a, output logic z); assign z = a inside {8'hf0, 8'h01}; endmodule
