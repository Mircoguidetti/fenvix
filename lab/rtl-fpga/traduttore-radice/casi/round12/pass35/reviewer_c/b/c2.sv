module t(input clk, input signed [7:0] d, input signed [3:0] e, output logic signed [11:0] y, z, w); assign y = d * e; assign z = e != 0 ? d / e : 0; assign w = (d >>> e[1:0]) + -e; endmodule
