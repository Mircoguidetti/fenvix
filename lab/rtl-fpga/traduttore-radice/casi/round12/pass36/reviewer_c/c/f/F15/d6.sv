module t(input logic signed [7:0] a, input logic [7:0] b, output logic signed [15:0] y, z, w); assign y = a * $signed(b[7:0]); assign z = a * b; assign w = a[7:0] * a; endmodule
