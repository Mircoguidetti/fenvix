module t_i4(input clk, input signed [31:0] a, output logic signed [31:0] o); wire signed [31:0] n [2]; assign n[0] = 32'sh80000000; assign n[1] = -1; assign o = n[0] / n[1]; endmodule
