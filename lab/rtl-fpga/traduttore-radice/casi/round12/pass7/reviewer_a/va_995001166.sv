//C clk=2@0
module case_995001166(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [3];
logic [7:0] m2 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m8_t; m8_t m8 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m9_t; m9_t m9 [2];
logic [7:0] m12 [3];
logic [7:0] m13 [3];
function automatic logic [7:0] f14(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m13[1] : f14(n-2'd1, x + m13[2]); endfunction
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = ((m2[0] | m2[2]) | (m1[0] - m1[1])); t4 = (m1[2] - (m1[0][7] ? m2[2] : m2[0])); /*verilator unroll_disable*/ for (int i5=0;i5<3;i5++) begin t3[2] = 1'(((m2[0] - m2[2]) | b)); m1[2][2] = 1'(m1[0]); end /*verilator unroll_disable*/ for (int i6=0;i6<3;i6++) begin m2[2][2] = 1'(((t4 > 8'h55) ? m2[1] : (s ? m1[0] : m2[1]))); m1[2][2] = 1'((s ? m1[2] : t4)); m2[0] = 8'((m2[2][6] ? m2[2] : (m1[0] + t3))); end t4[7:4] = 4'(({m2[1][3:0],m2[1][7:4]} ^ (m1[2] ^ 8'h48))); m2[2][2] = 1'((a[0] ? (m1[1] + a) : (m2[1][6] ? m1[1] : m1[1]))); t3 = 8'(((a | m2[2]) - 8'h71)); for (int i7=0;i7<3;i7++) begin m2[1] = 8'(t4); end m2[1] = t3; end
always_ff @(posedge clk) if (s) m8 <= '{default:0}; else begin logic [7:0] t10, t11; t10 = ((b[3] ? a : m9[0]) ^ (m9[0] & m9[1])); t11 = m8[0]; m8[1] <= 8'({b[3:0],b[7:4]}); m9[1][7:4] <= 4'(((m9[0] ^ m9[1]) - (t11 & t10))); m9[0] <= 8'((b[3] ? (m9[0] & b) : (m8[0] & 8'h65))); m8[0][7:4] <= 4'((t11 - (b | m8[1]))); t11 = 8'((a[0] ? (m9[1] + m9[0]) : 8'h79)); m8[1] <= t10; end
always_ff @(posedge clk) if (m9[1][2]) m12[0][3:0] <= 4'(((m9[1] ^ b) + m8[0])); else m12[0][7:4] <= 4'((m8[0][2] ? (m8[0] - a) : (8'h17 | b)));
always_ff @(posedge clk) if (s) m12[1][3:0] <= 4'((b ^ (b[3] ? m8[0] : m9[1]))); else m12[1][7:4] <= 4'(((b[3] ? a : 8'h8c) ^ (m9[1] - m8[0])));
always_ff @(posedge clk) m12[2] <= ((a[0] ? m8[0] : 8'h2b) ^ a);
always_ff @(posedge clk) begin logic [7:0] t15, t16; t15 = ((m8[0] + m9[1]) + (m12[1] & m13[2])); t16 = (m9[0] | (m9[0] | m13[2])); m13[2][2] <= 1'(((m8[1] & m9[1]) & (m9[1] & b))); if (m12[1][3]) begin if ((m13[0] > 8'h28)) begin m13[2] <= 8'((m12[2][2] ? m12[1] : (t16 ^ m13[1]))); m13[0][3:0] <= 4'(m9[0]); t15 = 8'(b); end else begin t16 = 8'((t16 | {m13[2][3:0],m13[2][7:4]})); t15[2] = 1'((m13[2] & m12[0])); t15[2] = 1'(m13[1]); end for (int i17=0;i17<cnt;i17++) begin m13[0][2] <= 1'(((m9[0] & m12[1]) + (a + t15))); m13[1] <= 8'(t15); end t16 = f14(2'd1, ((s ? m13[0] : m8[0]) + (m8[0] + t15))); end t15[2] = 1'(m8[1]); t15 = 8'(t15); m13[0] <= t16; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m2[2];
assign o6 = m8[0];
assign o7 = m8[1];
assign o8 = m9[0];
assign o9 = m9[1];
assign o10 = m12[0];
assign o11 = m12[1];
assign o12 = m12[2];
assign o13 = m13[0];
assign o14 = m13[1];
assign o15 = m13[2];
endmodule
