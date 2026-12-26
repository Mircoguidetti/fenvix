// s19 list with struct member
module t(input [15:0] a, output logic [7:0] g); struct packed {logic [7:0] x, y;} s; assign s = a; always @(s.x) g = s.x ^ s.y; endmodule
