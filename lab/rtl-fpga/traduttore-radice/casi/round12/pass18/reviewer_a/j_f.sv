module t_nf(input clk, input [7:0] a, output logic z); assign z = a inside {-8'sd16, 3}; endmodule
