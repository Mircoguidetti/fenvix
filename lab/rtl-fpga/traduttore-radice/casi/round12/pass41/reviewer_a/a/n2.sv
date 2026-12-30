// casts
module c1(input logic signed [15:0] a, v, input logic c, output logic [15:0] y); assign y = 8'(c ? a >> 4 : v); endmodule
module c2(input logic signed [3:0][7:0] a, input logic signed [31:0] v, input logic c, output logic [31:0] y); assign y = 12'(c ? a >> 4 : v); endmodule
module c3(input logic signed [7:0] x, input logic [15:0] y, output logic [15:0] z, w, u, t); assign z = y + 16'(x ** 2); assign w = y + $signed(x ** 2); assign u = y + $unsigned(x ** 2); assign t = y + (x ** 2); endmodule
module c4(input logic signed [7:0] x, input logic [15:0] y, output logic [15:0] z, w); assign z = y + (16'(x) ** 2); assign w = y + (16'(x ** 2) ** 2); endmodule
module c5(input logic signed [7:0] x, input logic [15:0] y, output logic [15:0] z, w); assign z = y + int'(x ** 3); assign w = y * 16'(-(x ** 2)); endmodule
module c6(input logic signed [2:0] e, input logic [15:0] g, output logic [15:0] y, z); always_comb begin y = 0; y[g & e] = 1; z = 0; z[g[3:0] & e] = 1; end endmodule
module c7(input logic signed [2:0] e, input logic signed [15:0] g, output logic [15:0] y); always_comb begin y = 0; y[g & e] = 1; end endmodule
module c8(input logic signed [3:0] m, output logic [4:0] y, z, w); logic x [5], x2 [5], x3 [5]; always_comb begin foreach (x[k]) begin x[k] = 0; x2[k] = 0; x3[k] = 0; end if (m >= 0 && m <= 4) begin x[$signed(3'(m))] = 1; x2[$signed($unsigned(3'(m)))] = 1; x3[$signed({m[2:0]})] = 1; end foreach (x[k]) begin y[k] = x[k]; z[k] = x2[k]; w[k] = x3[k]; end end endmodule
module c9(input logic signed [3:0] m, input logic [4:0] d, output logic y, z, w); logic x [5]; always_comb foreach (x[k]) x[k] = d[k]; assign y = x[$signed(3'(m))]; assign z = x[$signed($unsigned(3'(m)))]; assign w = x[$signed(m[2:0])]; endmodule
module c10(input longint a, input logic signed [2:0] b, input logic [31:0] d, output logic y, z); wire [0:31] v = d; localparam longint N = 31; assign y = v[N - (a + b)]; assign z = v[(31 - a) - b]; endmodule
module c11(input logic [3:0] a, b, input logic [15:0] d, output logic y, z, w); assign y = d[(a - a) + 5]; assign z = d[(a ^ a) + 4'd3]; logic [7:0] r; assign r = d[(a - a) +: 8]; assign w = ^r; endmodule
