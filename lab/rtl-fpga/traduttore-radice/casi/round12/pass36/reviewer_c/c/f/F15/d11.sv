module t(input logic signed [15:0] a, input logic s, output logic signed [31:0] y, z); assign y = s ? a : 16'h0; assign z = s ? a : '0; endmodule
