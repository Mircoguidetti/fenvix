//C clk=2@0
module case_995310132(input clk, input [7:0] a, b, output [7:0] q0, output [7:0] q1, output [7:0] q2, output [7:0] q3);
logic [7:0] g0, g1, g2, r0, r1, r2, w0;
logic [7:0] m [4];
logic [7:0] k [2];
assign w0 = r0 ^ {r1[3:0], r1[7:4]};
logic [7:0] o21;
logic [7:0] o24;
task automatic f1(input logic [1:0] n, output logic [7:0] p2, input logic [7:0] p3, output logic [7:0] p4); logic [7:0] l5; l5 = p3; p2 = (l5 ^ 8'hb5); p4 = ((p3 + p3) & (l5 ^ l5)); if (((p3 | g0) + (p3 + g0)) > 8'h78) begin p2 = 8'(((g0 > 8'h53 ? p4 : p2) - (p3 + g0))); g0[3:0] = 8'((p2 > (l5 & p2) ? (p3 + p4) : (p2 ^ l5))); end g0 = 8'(p4); if (n != 0 && l5 > 8'h26) f1(n-2'd1, p2, l5, p4); p4 = 8'(((p4 ^ g0) ^ 8'h0f)); endtask
function automatic logic [7:0] f6(input logic [1:0] n, input logic [7:0] p7, input logic [7:0] p8, input logic [7:0] p9); logic [7:0] l10; l10 = ((p7 & p7) > p7 ? (p8 ^ p7) : p9); for (int i11=0;i11<3;i11++) begin l10 = 8'(((l10 - p9) ^ (p7 ^ p9))); if (l10[i11]) l10 = 8'(p7); end for (int i12=0;i12<3;i12++) begin l10 = 8'(l10); if (l10[i12]) l10 = 8'(((p9 ^ l10) ^ (p8 + p7))); end for (int i13=0;i13<3;i13++) begin l10[3:0] = 8'(((l10 - p8) + (l10 | p8))); if (l10[i13]) l10 = 8'(p8); end if (n != 0) return f6(n-2'd1, (l10 + l10), p9, l10) ^ ((p9 + 8'h0b) - (p7 | l10)); return (p7 | p8); endfunction
task automatic f14(input logic [1:0] n, output logic [7:0] p15, ref logic [7:0] p16); logic [7:0] l17; l17 = (p16 | (p16 & p16)); p15 = p16; if (((l17 + l17) ^ (l17 > p16 ? p16 : p16)) > 8'he7) begin p16 = 8'(((8'h02 - p16) | (l17 + l17))); l17 = 8'(((p15 & 8'hd5) - (8'h84 | 8'h1d))); end else p15[3:0] = 8'(((l17 > p15 ? p15 : p15) & (8'h47 + l17))); for (int i18=0;i18<3;i18++) begin l17[3:0] = 8'(l17); if (l17[i18]) p15[3:0] = 8'(((p15 + p15) + (8'he1 | p15))); end p15 = 8'(((p15 | l17) > (p15 + p16) ? p16 : (8'hf0 ^ p15))); if (n != 0) f14(n-2'd1, p16, p16);  endtask
always_comb begin logic [7:0] t19, t20; g0 = (a + (8'hd7 + b)); t19 = ((8'h6e ^ a) + (b ^ a)); t20 = (a ^ (b ^ b)); f14(3, g0, t19); f14(1, t19, g0); o21 = t19 ^ g0; end
always_ff @(posedge clk) begin logic [7:0] t22, t23; g2 = ((8'he7 | a) + b); t22 = b; t23 = a; t23 = f6(2, (a - b), g2, (r0 + (r1 - t22))) + t23; f14(3, t23, t22); if (f6(3, (t23 ^ t23), ((r1 + t23) > (t22 + r0) ? (t23 - t23) : (t22 & a)), t22) > 8'h73) t22 = ((b > g2 ? g2 : a) + (r1 - b)); if (((r1 ^ t22) - (t22 + t23)) > 8'h94) f14(1, t23, t23); o24 <= t22 ^ g2; end
always_ff @(posedge clk) begin r0 <= a ^ r1; r1 <= r2 + b; r2 <= a; k[0] <= r0; k[1] <= k[0]; end
assign q0 = o21;
assign q1 = g0;
assign q2 = o24;
assign q3 = g2;
endmodule
