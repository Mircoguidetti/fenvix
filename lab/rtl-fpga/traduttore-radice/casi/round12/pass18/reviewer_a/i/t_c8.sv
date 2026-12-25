module t_c8(input clk, input signed [7:0] a, b, output logic z); assign z = (a) inside {[16'd240:16'd250], 3}; endmodule
