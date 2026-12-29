module t(input logic [7:0] a, b, output logic [7:0] y); let mx(x, z) = (x > z) ? x : z; assign y = mx(a, b); endmodule
