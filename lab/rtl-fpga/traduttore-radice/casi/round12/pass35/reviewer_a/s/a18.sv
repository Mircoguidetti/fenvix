module t(input [3:0] a, output [7:0] y); wire signed [3:0] s = a; wire [7:0] u = s; wire signed [7:0] w = {s}; assign y = u ^ w ^ 8'(s) ^ 8'(signed'(a)) ^ unsigned'(s); endmodule
