module t_m1(input clk, input signed [7:0] a, output logic z); assign z = a inside {8'd240, 3}; endmodule
module t_m2(input clk, input signed [7:0] a, output logic z); assign z = a inside {[8'd200:8'd250], [0:9]}; endmodule
module t_m3(input clk, input signed [7:0] a, output logic z); localparam [7:0] K = 240; assign z = a inside {K, 3}; endmodule
