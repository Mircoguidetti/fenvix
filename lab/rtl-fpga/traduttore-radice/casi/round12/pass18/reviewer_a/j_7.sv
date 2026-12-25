module t_n7(input clk, input signed [7:0] a, output logic z); localparam logic [15:0] L = 240, H = 250; assign z = a inside {[L:H]}; endmodule
