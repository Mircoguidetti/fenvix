module t(input clk, input [65:0] a, b, input [3:0] c, output logic y, z, w); wire [64:0] s = a[64:0] + b[64:0]; wire [64:0] n = ~a[64:0]; wire [65:0] u=a-b;
 assign y = s[64] ^ c[0] ^ c[1]; assign z = n[64] & c[2] & c[3]; assign w = (u[65:64]==2'b11) | c[0]; endmodule
