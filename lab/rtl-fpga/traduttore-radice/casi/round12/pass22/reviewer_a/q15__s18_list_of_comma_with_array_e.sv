// s18 list of comma with array elem
module t(input [7:0] a, b, output logic [7:0] g); logic [7:0] m [2]; assign m[0] = a; assign m[1] = b; always @(m[0]) g = m[0] ^ m[1]; endmodule
