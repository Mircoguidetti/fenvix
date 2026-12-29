module t(input logic [1:0] s, input logic [7:0] a, b, output logic [7:0] y); wire [7:0] bus; assign bus = s[0] ? a : 8'bz; assign bus = s[1] ? b : 8'bz; assign y = bus; endmodule
