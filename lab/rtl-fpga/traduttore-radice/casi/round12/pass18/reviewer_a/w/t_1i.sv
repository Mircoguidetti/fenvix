module t_1i(input clk, input signed [7:0] a, b, output logic z); assign z = (a > b ? a : b) inside {8'hf0, [0:3]}; endmodule
