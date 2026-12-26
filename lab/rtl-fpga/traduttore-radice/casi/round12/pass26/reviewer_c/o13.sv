module o13(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
wire (strong1, pull0) x = a[0]; tri1 t; assign t = a[1] ? b[0] : 1'bz; assign q = {x, t}; wire [7:0] y; bufif1 g[7:0](y, a, b); pulldown p[7:0](y); assign r = y; nand n1(s[0], a[0], a[1], a[2]); xor (s[1], a[3], b[3]); assign s[7:2] = 0;
endmodule
