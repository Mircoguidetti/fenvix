module t(input logic [7:0] a, b, output logic [7:0] y); logic [7:0] x = a & b; assign y = x; endmodule
