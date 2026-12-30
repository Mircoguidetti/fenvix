module subd #(parameter bit WIDE = 1, parameter int S = 1, O = 0)(input logic [15:0] v, input logic [2:0] i, output logic [7:0] y); always_comb begin y = '0; if (WIDE) y = v[i*S + O +: 8]; end endmodule
module d1(input logic [15:0] v, input logic [2:0] i, output logic [7:0] y, z); subd #(1, 1, 0) a(v, i, y); subd #(0, 0, 12) b(v, i, z); endmodule
module d2(input logic [15:0] v, input logic [2:0] i, output logic [7:0] y); localparam S = 0; localparam bit W = 0; always_comb begin y = '0; if (W) y = v[i*S + 12 +: 8]; end endmodule
module d3(input logic [15:0] v, input logic [2:0] i, input logic en, output logic [7:0] y); localparam S = 0; localparam bit W = 0; always_comb begin y = '0; if (en && W) y = v[i*S + 12 +: 8]; end endmodule
module subl #(parameter int L = 2, W = 8)(input logic [L*W-1:0] v, input logic [$clog2(L)-1:0] s, output logic [W-1:0] y); assign y = L == 1 ? v[W-1:0] : v[s*W +: W]; endmodule
module d4(input logic [15:0] v, input logic s, output logic [7:0] y, z); subl #(2, 8) a(v, s, y); subl #(1, 8) b(v[7:0], 1'b0, z); endmodule
module d5(input logic [3:0][7:0] v, input logic [1:0] s, output logic [3:0] y); localparam S = 0; assign y = v[s*S + 3][s*S + 4 +: 4]; endmodule
module d6(input logic [31:0] v, input logic [1:0] s, output logic [7:0] y); localparam S = 0; assign y = v[s*S + 31 -: 8]; endmodule
module d7(input logic [31:0] v, input logic [1:0] s, output logic [7:0] y); localparam S = 0; assign y = 8'(v[s*S + 28 +: 4]) + v[s*S +: 8]; endmodule
module d8(input logic [31:0] v, input logic [1:0] s, output logic [15:0] y); localparam S = 0; assign y = {v, v}[s*S + 24 +: 16]; endmodule
module d9(input logic signed [31:0] v, input logic [1:0] s, output logic [7:0] y); localparam S = 0; logic [35:28] n; assign n = v[7:0]; assign y = n[s*S + 28 +: 8] ^ n[s*S + 35 -: 8]; endmodule
module d10(input logic [31:0] v, input logic [1:0] s, output logic [7:0] y); localparam S = 0; wire [0:31] n = v; assign y = n[s*S + 24 +: 8] ^ n[s*S + 7 -: 8]; endmodule
