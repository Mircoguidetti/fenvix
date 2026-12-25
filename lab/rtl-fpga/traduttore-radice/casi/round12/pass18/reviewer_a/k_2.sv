module t_m2(input clk, input signed [7:0] a, output logic z); assign z = a inside {[8'd200:8'd250], [0:9]}; endmodule
