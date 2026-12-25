module t_c5(input clk, input signed [7:0] a, b, output logic z); assign z = (a + b) inside {[-100:-1], 8'd200}; endmodule
