//C clk=2@0
module case_995300002(input clk, input [7:0] a, b, output [7:0] q0, output [7:0] q1);
logic [7:0] g0, g1, g2, r0, r1, r2, w0;
logic [7:0] m [4];
logic [7:0] k [2];
assign w0 = r0 ^ {r1[3:0], r1[7:4]};
logic [7:0] o12;
function automatic logic [7:0] f1(input logic [1:0] n, const ref logic [7:0] p2, input logic [7:0] p3, input logic [7:0] p4); logic [7:0] l5; l5 = p3; l5[3:0] = 8'(p2); l5[3:0] = 8'((p4 ^ p4)); if (n != 0 && 8'h7c > 8'hb4) return f1(n-2'd1, p3, (l5 > p2 ? (l5 - p4) : l5), p3) ^ (l5 | (p4 > 8'h06 ? p3 : p4)); return ((p4 ^ 8'h3a) ^ p3); endfunction
task automatic f6(input logic [1:0] n, output logic [7:0] p7); logic [7:0] l8; l8 = ((8'ha5 | 8'ha5) & (8'ha5 - 8'h88)); p7 = ((8'h45 > g2 ? g2 : l8) + g2); if (((p7 > l8 ? p7 : l8) > g2 ? (r0 ^ g2) : (l8 ^ g2)) > 8'hf9) begin p7 = 8'((l8 - r0)); p7[3:0] = 8'(((r0 | r0) ^ (8'h77 & g2))); end if ((8'h0a & r0) > 8'h93) begin l8[3:0] = 8'(g2); g2 = 8'((p7 | (l8 | r0))); end else l8 = 8'(((r0 & r0) + (l8 ^ p7))); for (int i9=0;i9<3;i9++) begin l8 = 8'(((p7 & 8'h6e) + (g2 | r0))); if (g2[i9]) g2 = 8'(g2); end if (n != 0 && ((8'h99 | r0) - p7) > 8'h47) f6(n-2'd1, p7); g2 = 8'(p7); endtask
always_ff @(posedge clk) begin logic [7:0] t10, t11; g1 = ((a & a) & (a - 8'hf1)); t10 = b; t11 = ((a - b) ^ (a | a)); t11 = f1(3, r0, ((g1 - w0) - r0), (r1 - r0)) + ((b | g1) - (g1 | 8'h7d)); t11 = b ^ f1(1, b, ((b ^ t10) & (r1 - b)), t10); o12 <= t10 ^ g1; end
always_ff @(posedge clk) begin r0 <= a ^ r1; r1 <= r2 + b; r2 <= a; k[0] <= r0; k[1] <= k[0]; end
assign q0 = o12;
assign q1 = g1;
endmodule
