module t_nc(input clk, input signed [7:0] a, output logic z); assign z = a inside {8'hf0, [0:3]}; endmodule
