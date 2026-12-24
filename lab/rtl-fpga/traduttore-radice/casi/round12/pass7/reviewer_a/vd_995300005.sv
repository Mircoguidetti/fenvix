//C clk=2@0
module case_995300005(input clk, input [7:0] a, b, output [7:0] q0, output [7:0] q1, output [7:0] q2, output [7:0] q3);
logic [7:0] g0, g1, g2, r0, r1, r2, w0;
logic [7:0] m [4];
logic [7:0] k [2];
assign w0 = r0 ^ {r1[3:0], r1[7:4]};
logic [7:0] o16;
logic [7:0] o19;
function automatic logic [7:0] f1(input logic [1:0] n, const ref logic [7:0] p2, input logic [7:0] p3); logic [7:0] l4; l4 = ((p3 ^ p2) ^ (8'h0e & p2)); g2 = 8'(((l4 & p3) - (p3 - p3))); g2 = 8'(((l4 | l4) - p3)); if (n != 0) return f1(n-2'd1, p2, g2) ^ ((p2 & p3) > (p2 - l4) ? (p3 & p2) : p2); return p2; endfunction
task automatic f5(input logic [1:0] n, output logic [7:0] p6, output logic [7:0] p7); logic [7:0] l8; l8 = ((8'hde & 8'hbd) + (8'h56 ^ 8'h56)); p6 = ((l8 - l8) - l8); p7 = ((8'h23 ^ l8) ^ 8'had); p6 = 8'(((l8 & p7) ^ l8)); if (n != 0 && (l8 & (p7 > p6 ? p6 : p7)) > 8'he5) f5(n-2'd1, p6, p7); p7 = 8'(l8); endtask
task automatic f9(input logic [1:0] n, ref logic [7:0] p10, output logic [7:0] p11, inout logic [7:0] p12); logic [7:0] l13; l13 = p10; p11 = p10; p12[3:0] = 8'((p10 - (l13 & p10))); if (n != 0) f9(n-2'd1, p10, p11, p12); p12 = 8'(((p11 ^ p10) & p10)); endtask
always_comb begin logic [7:0] t14, t15; g2 = ((b > b ? a : a) | (a - b)); t14 = a; t15 = ((a + b) + 8'hf4); g2 = (t15 & (b + t15)) ^ f1(3, a, a); f5(a[1:0], t14, t14); f9(1, t14, t14, t15); o16 = t14 ^ g2; end
always_comb begin logic [7:0] t17, t18; g1 = a; t17 = ((b + a) + (b & b)); t18 = ((8'hbb & b) + (a + b)); if (((t18 & b) > t17 ? (8'h28 ^ t18) : (a | t17)) > 8'hfa) f9(1, g1, g1, g1); if (((t18 - g1) > (b + t17) ? (t17 ^ t17) : (a | b)) > 8'h74) f9(3, t18, t18, g1); o19 = t17 ^ g1; end
always_ff @(posedge clk) begin r0 <= a ^ r1; r1 <= r2 + b; r2 <= a; k[0] <= r0; k[1] <= k[0]; end
assign q0 = o16;
assign q1 = g2;
assign q2 = o19;
assign q3 = g1;
endmodule
