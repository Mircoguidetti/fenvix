module t(input clk, input [7:0] a, b, input [2:0] s, output logic signed [15:0] y0, y1, y2, y3, output logic [7:0] y4, y5, output logic [31:0] y6, y7, output logic [3:0] y8, output logic y9);
 logic signed [7:0] sa, sb; assign sa = a; assign sb = b; typedef enum logic signed [3:0] {M = -3, Z = 0, P = 5} e; e st;
 always_comb begin y0 = sa * sb >>> s; y1 = (sa + b) >>> 1; y2 = s[0] ? sa : b; y3 = s[0] ? sa : sb; y4 = -a / 3; y5 = sa / -8'sd4 + sa % 3; y6 = {sa[7:4], b} + sb; y7 = sa ** 2 - (2 ** s) + (s > -1); y8 = sa[3:0] + 4'(sb >>> 4); y9 = sa < b; end
 always_ff @(posedge clk) case (st) M: st <= Z; Z: st <= sa < sb ? P : M; P: if (st > Z) st <= e'(st - 8); default: st <= Z; endcase
endmodule
