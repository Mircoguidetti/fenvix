// a delay line, a leaf of two sizes: nothing can go past the end
module n7_l #(parameter N = 2) (input clk, input [7:0] d, output [7:0] q); logic [7:0] s [N]; for (genvar g = 0; g < N; g++) begin : st if (g == 0) always_ff @(posedge clk) s[0] <= d; else always_ff @(posedge clk) s[g] <= s[g-1]; end assign q = s[N-1]; endmodule
module n7 (input clk, input [7:0] a, b, output [7:0] y, z); n7_l #(2) u0(clk, a, y); n7_l #(3) u1(clk, b, z); endmodule
module n8_l #(parameter N = 2) (input clk, input [7:0] d, input [N-1:0] e, output [7:0] q); logic [7:0] s [N]; for (genvar g = 0; g < N; g++) begin : st always_ff @(posedge clk) if (e[g]) s[g] <= d; end assign q = s[0] ^ s[N-1]; endmodule
module n8 (input clk, input [7:0] a, b, output [7:0] y, z); n8_l #(2) u0(clk, a, b[1:0], y); n8_l #(4) u1(clk, b, a[3:0], z); endmodule
module n9_l #(parameter N = 2) (input clk, input [7:0] d [N], output logic [7:0] q [N]); for (genvar g = 0; g < N; g++) always_ff @(posedge clk) q[g] <= d[g]; endmodule
module n9 (input clk, input [7:0] a, b, output [7:0] y, z); logic [7:0] i2 [2], o2 [2], i4 [4], o4 [4]; assign i2 = '{a, b}; assign i4 = '{a, b, ~a, ~b}; n9_l #(2) u0(clk, i2, o2); n9_l #(4) u1(clk, i4, o4); assign y = o2[0] ^ o2[1]; assign z = o4[0] + o4[3]; endmodule
module na_l #(parameter N = 2) (input clk, input [7:0] d, input [N-1:0] e, output [7:0] q); logic [7:0] s [N]; always_ff @(posedge clk) for (int g = 0; g < N; g++) if (e[g]) s[g] <= d; assign q = s[0] ^ s[N-1]; endmodule
module na (input clk, input [7:0] a, b, output [7:0] y, z); na_l #(2) u0(clk, a, b[1:0], y); na_l #(4) u1(clk, b, a[3:0], z); endmodule
module nb_l #(parameter N = 2) (input clk, input [7:0] d, output [N-1:0][7:0] q); for (genvar g = 0; g < N; g++) always_ff @(posedge clk) q[g] <= d + 8'(g); endmodule
module nb (input clk, input [7:0] a, b, output [15:0] y, output [31:0] z); nb_l #(2) u0(clk, a, y); nb_l #(4) u1(clk, b, z); endmodule
