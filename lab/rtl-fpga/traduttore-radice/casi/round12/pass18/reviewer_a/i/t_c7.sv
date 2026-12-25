module t_c7(input clk, input signed [7:0] a, b, output logic z); assign z = (b[0] ? a : b) inside {16'd240, 16'd3}; endmodule
