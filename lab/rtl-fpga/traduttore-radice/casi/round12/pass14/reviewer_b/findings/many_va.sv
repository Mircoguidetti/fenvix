//C clk=2@0
module c736000000(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [3];
logic [7:0] m2 [2];
always_ff @(posedge clk) if (a[0]) m1[0][3:0] <= 4'((b + (b & 8'h5f))); else m1[0][7:4] <= 4'(((b - b) | (a[0] ? a : 8'h4e)));
always_ff @(posedge clk) m1[1] <= (b - (8'h48 & 8'h20));
always_ff @(posedge clk) if ((b > 8'h94)) m1[2][3:0] <= 4'(a); else m1[2][7:4] <= 4'({b[3:0],b[7:4]});
always_ff @(posedge clk) m2[0] <= {m1[0][3:0],m1[0][7:4]};
always_ff @(posedge clk) if (s) m2[1][3:0] <= 4'(((m1[1] - a) ^ (m1[1] | b))); else m2[1][7:4] <= 4'((m1[2][7] ? (a + m1[0]) : (8'h83 | a)));
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
endmodule

//C clk=2@0
module c736000001(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [2];
logic [7:0] m2 [2];
logic [7:0] m5 [3];
logic [7:0] m6 [3];
function automatic logic [7:0] f7(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m6[0] : f7(n-2'd1, x + m6[2]); endfunction
always_comb begin m1[0] = ((a ^ 8'h90) + 8'h47); m1[1] = ((b | a) + (b & b)); m1[0] = ((b[3] ? m1[0] : m1[0]) + (m1[0] & m1[0])); end
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = ((a & m1[0]) + m2[1]); t4 = ((8'h5c ^ a) | b); t4 = 8'(((m2[0] + t3) | m2[1])); m2[0] <= 8'(((t3 | a) | 8'h55)); m2[0][7:4] <= 4'(m2[0]); m2[0] <= t3; end
always_ff @(posedge clk) begin logic [7:0] t8, t9; t8 = ((m6[1] | m2[1]) & (m6[1] & m2[0])); t9 = ((m2[1] | m6[1]) + (m5[1] + 8'he9)); m5[0][2] = 1'(({t9[3:0],t9[7:4]} + (a[0] ? m5[0] : m5[0]))); if (b[3]) begin for (int i10=0;i10<cnt;i10++) begin t9 = 8'(m6[2]); m5[1] = 8'(((a[0] ? m5[0] : m5[0]) + 8'h89)); end if (a[0]) begin m5[2] = 8'(((m6[2] | b) + (t8 ^ t8))); m5[1][7:4] = 4'(((a ^ t8) | {m6[2][3:0],m6[2][7:4]})); m6[2][7:4] = 4'((m2[1] | {m6[2][3:0],m6[2][7:4]})); end end m6[1][3:0] = 4'({a[3:0],a[7:4]}); t9 = 8'(m6[1]); m6[0] = t8; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m5[0];
assign o5 = m5[1];
assign o6 = m5[2];
assign o7 = m6[0];
assign o8 = m6[1];
assign o9 = m6[2];
endmodule

//C clk=2@0
module c736000002(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13);
logic [7:0] m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m3_t; m3_t m3 [4];
logic [7:0] m8 [4];
always_comb begin m1[0] = ((b[3] ? b : 8'h92) ^ (a + 8'h1f)); m1[1] = (b ^ a); m1[2] = ((8'h84 & 8'h34) | b); m1[3] = ((8'h93 & 8'h29) - a); m1[0][3:0] = 4'(((s ? m1[3] : a) | (m1[2] & m1[3]))); m1[3][2] = 1'(((m1[0] + b) - (m1[2] - b))); if (a[0]) begin m1[0] = ((a[0] ? m1[0] : m1[2]) ^ m1[3]); m1[0][2] = 1'(m1[3]); end else begin if ((m1[0] > 8'ha2)) begin m1[1][7:4] = 4'(a); m1[3] = 8'((((m1[2] > 8'hce) ? m1[0] : m1[1]) - m1[0])); end else begin m1[1] = 8'((m1[3] & (a[0] ? m1[2] : m1[2]))); m1[0] = 8'(((m1[0] + m1[2]) ^ a)); m1[2] = 8'(m1[1]); end m1[1] = 8'(m1[2]); m1[3][3:0] = 4'(((m1[0] - m1[0]) - m1[1])); end end
always_ff @(posedge clk) m2[0] <= ((m1[1] + m1[3]) | (m1[1] ^ m1[1]));
always_ff @(posedge clk) if (s) m2[1][3:0] <= 4'(((a[0] ? b : 8'h8c) ^ {m1[3][3:0],m1[3][7:4]})); else m2[1][7:4] <= 4'(((m1[1] > 8'h77) ? (m1[2][6] ? a : m1[2]) : (b[3] ? 8'h6e : m1[1])));
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = m3[2]; t5 = ((m3[2] - 8'h9c) & (m3[3] + m1[1])); m3[0][7:4] <= 4'(((8'h5d | 8'h45) & (m3[1] & b))); t5[7:4] = 4'((b + (m2[1] - b))); if (s) begin /*verilator unroll_disable*/ for (int i6=0;i6<3;i6++) begin m3[2] <= 8'(m1[2]); t5 = 8'(((t4 & m1[3]) ^ (m2[1] | b))); end if (a[0]) begin t4[7:4] = 4'((m1[1][2] ? (m1[0] & 8'hdc) : a)); m3[2] <= 8'(((t5 | t4) + (t5 + m2[0]))); end else begin t4[7:4] = 4'((m3[1] & (s ? t5 : 8'h1e))); end t4[3:0] = 4'((t4 - {m3[3][3:0],m3[3][7:4]})); end else begin m3[2] <= 8'(m1[3]); m3[3] <= {m3[1][3:0],m3[1][7:4]}; /*verilator unroll_disable*/ for (int i7=0;i7<3;i7++) begin m3[2][2] <= 1'({m3[1][3:0],m3[1][7:4]}); m3[0] <= 8'(m3[3]); m3[0] <= 8'(t4); end end m3[1][2] <= 1'(m3[2]); m3[1] <= t5; end
always_comb begin m8[0] = m1[3]; m8[1] = (a + (m3[0] | m3[3])); m8[2] = (m1[1] | (m1[2] + m2[0])); m8[3] = (m1[3] & (m1[1] - 8'h7d)); m8[0] = 8'(((a[7] ? m3[2] : m8[3]) + m8[0])); m8[0] = 8'(((m3[1] & a) & m1[2])); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m3[0];
assign o7 = m3[1];
assign o8 = m3[2];
assign o9 = m3[3];
assign o10 = m8[0];
assign o11 = m8[1];
assign o12 = m8[2];
assign o13 = m8[3];
endmodule

//C clk=2@0
module c736000003(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13);
logic [7:0] m1 [2];
logic [7:0] m2 [4];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[3] : f3(n-2'd1, x + m1[0]); endfunction
logic [7:0] m7 [2];
logic [7:0] m8 [3];
logic [7:0] m9 [3];
function automatic logic [7:0] f10(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m9[2] : f10(n-2'd1, x + m8[0]); endfunction
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = m1[1]; t5 = ((m2[2] + m1[0]) - m1[0]); m2[3][7:4] <= 4'(((t4 & a) & (m2[1] | t5))); m1[1] <= 8'(((a[0] ? t4 : m2[1]) ^ (b + m2[0]))); if (b[3]) begin if ((t4 > 8'h5e)) begin m1[0][3:0] <= 4'(m2[0]); t5[2] = 1'((m2[1] | (t5 - 8'h9f))); end m2[3][7:4] <= 4'((s ? ((m1[0] > 8'h20) ? t4 : m2[2]) : {t4[3:0],t4[7:4]})); end else begin t5 = 8'(((b[3] ? m1[1] : m1[1]) | (m2[1] & m2[2]))); t4[2] = 1'((t4 ^ {b[3:0],b[7:4]})); end t4[3:0] = 4'((s ? b : (m1[0] - b))); /*verilator unroll_disable*/ for (int i6=0;i6<3;i6++) begin m2[0][3:0] <= 4'((s ? (a + m1[1]) : (m2[3] & m1[0]))); m2[0] <= 8'(((s ? 8'h4d : t5) | (t4 - m2[2]))); end m1[1] <= t4; end
always_comb begin m7[0] = m2[3]; m7[1] = ({b[3:0],b[7:4]} | (m2[1] + b)); m7[1] = m7[1]; if (m2[1][2]) begin m7[1][2] = 1'(8'h9d); m7[0] = 8'({m7[1][3:0],m7[1][7:4]}); m7[0] = 8'((a[0] ? m2[2] : (m2[0] ^ m1[1]))); end else begin m7[0] = 8'((m2[3] - m1[1])); if (b[3]) begin m7[0] = 8'(m7[1]); m7[1][3:0] = 4'(({m1[0][3:0],m1[0][7:4]} + {m2[2][3:0],m2[2][7:4]})); m7[1][3:0] = 4'((m7[0] - (m2[0] & b))); end else begin m7[1][2] = 1'(((m2[1][3] ? m2[3] : m7[1]) ^ a)); m7[0] = 8'(m2[3]); m7[0] = 8'(((a & m7[0]) & m7[1])); end end m7[1][3:0] = 4'((m7[0] + a)); end
always_ff @(posedge clk) begin logic [7:0] t11, t12; t11 = (m8[0] + (m9[0] - m9[1])); t12 = m2[2]; m8[1][3:0] <= 4'(m8[2]); /*verilator unroll_disable*/ for (int i13=0;i13<3;i13++) begin m8[2] <= 8'((s ? (m2[0] & m1[0]) : m1[1])); end t12[7:4] = 4'(m8[1]); m9[2] <= t11; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
assign o6 = m7[0];
assign o7 = m7[1];
assign o8 = m8[0];
assign o9 = m8[1];
assign o10 = m8[2];
assign o11 = m9[0];
assign o12 = m9[1];
assign o13 = m9[2];
endmodule

//C clk=2@0
module c736000004(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15);
logic [7:0] m1 [3];
logic [7:0] m2 [3];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[2] : f3(n-2'd1, x + m2[2]); endfunction
logic [7:0] m7 [4];
logic [7:0] m10 [4];
logic [7:0] m11 [2];
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = (m2[1] | m1[0]); t5 = 8'h9d; if (a[0]) begin m1[0] <= 8'((((b > 8'ha4) ? a : t5) ^ (m2[1] + 8'h63))); end if (m1[1][4]) begin if (s) begin t4 = 8'(a); end else begin m1[2][2] <= 1'((m1[2] & m2[1])); m2[2][3:0] <= 4'((t5 + m2[1])); m2[1] <= 8'(t5); end if (s) begin m1[2] <= 8'(m1[2]); m2[0] <= 8'((t4 ^ (m2[2] | m1[0]))); end end t5 = 8'(m2[2]); if (t4[6]) begin m2[2] <= 8'(m1[2]); for (int i6=0;i6<3;i6++) begin m1[1] <= 8'(({m2[2][3:0],m2[2][7:4]} ^ m1[1])); m1[2] <= 8'({t5[3:0],t5[7:4]}); m2[0] <= 8'((a[0] ? (t5 + a) : t4)); end end m2[2] <= t5; end
always_ff @(posedge clk) if (s) m7 <= '{default:0}; else begin logic [7:0] t8, t9; t8 = (m7[3] ^ (m7[3] ^ m7[2])); t9 = ((m7[0] | m7[3]) ^ m2[0]); t8 = 8'(((m7[0] & m2[2]) & 8'h16)); m7[2][2] <= 1'(m7[1]); m7[0] <= (t8 - t8); m7[1][7:4] <= 4'(m2[2]); m7[1] <= t9; end
always_ff @(posedge clk) m10[0] <= (m1[1] - (m7[2] & m2[2]));
always_ff @(posedge clk) if (b[3]) m10[1][3:0] <= 4'({m1[1][3:0],m1[1][7:4]}); else m10[1][7:4] <= 4'(((m7[1] > 8'he8) ? m1[2] : (m1[0] & m2[1])));
always_ff @(posedge clk) m10[2] <= (s ? m1[2] : m7[0]);
always_ff @(posedge clk) if ((m1[2] > 8'h18)) m10[3][3:0] <= 4'((b[3] ? (b ^ m2[2]) : (s ? m1[2] : 8'h11))); else m10[3][7:4] <= 4'(m7[2]);
always_comb begin m11[0] = (b | (m10[0] | m10[3])); m11[1] = ((m2[0] | m7[3]) | m10[3]); if ((m2[1] > 8'h5b)) begin m11[1][7:4] = 4'({m7[3][3:0],m7[3][7:4]}); end end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m2[2];
assign o6 = m7[0];
assign o7 = m7[1];
assign o8 = m7[2];
assign o9 = m7[3];
assign o10 = m10[0];
assign o11 = m10[1];
assign o12 = m10[2];
assign o13 = m10[3];
assign o14 = m11[0];
assign o15 = m11[1];
endmodule

//C clk=2@0
module c736000006(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
logic [7:0] m1 [2];
logic [7:0] m2 [3];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[2] : f3(n-2'd1, x + m1[0]); endfunction
logic [7:0] m6 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m7_t; m7_t m7 [3];
function automatic logic [7:0] f8(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m6[1] : f8(n-2'd1, x + m6[0]); endfunction
typedef struct packed {logic [2:0] h; logic [4:0] l;} m15_t; m15_t m15 [2];
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = (s ? (m1[1] + 8'h72) : m2[0]); t5 = ((m2[2] ^ m2[1]) | (m2[1] | m2[1])); if (b[3]) begin t5[7:4] = 4'((s ? a : t4)); end else begin t4 = 8'({t5[3:0],t5[7:4]}); if (m2[2][4]) begin m2[2] <= 8'(((m2[1] - 8'h6c) | (t5 | m1[0]))); t4[7:4] = 4'(8'hee); end else begin m2[0][7:4] <= 4'((m2[2] | m2[2])); m1[1][7:4] <= 4'(m2[0]); t5[3:0] = 4'(m1[1]); end end m2[2] <= 8'((m2[2] | (8'h65 ^ m2[2]))); t4[3:0] = 4'(((b[3] ? b : m2[1]) - m2[0])); m2[0] <= t5; end
always_ff @(posedge clk) begin logic [7:0] t9, t10; t9 = (m7[1] - m7[0]); t10 = {m2[1][3:0],m2[1][7:4]}; if (b[3]) begin m6[0] = 8'(m7[1]); m7[2] = 8'({t9[3:0],t9[7:4]}); for (int i11=0;i11<3;i11++) begin m7[1][2] = 1'(m7[2]); end end else begin m6[0][3:0] = 4'(m7[1]); end for (int i12=0;i12<cnt;i12++) begin t10[7:4] = 4'(((b > 8'h66) ? (m2[1][1] ? t9 : m6[0]) : (8'hc2 - m2[2]))); t9 = 8'((b[3] ? {m1[1][3:0],m1[1][7:4]} : (t9 ^ t9))); end m6[1][2] = 1'((8'h7d - (m1[0] & m7[2]))); m7[1][2] = 1'((t10 - m7[0])); if (s) begin m6[0][7:4] = 4'(m6[1]); t9[7:4] = 4'(((m7[0] - m2[1]) + {m1[1][3:0],m1[1][7:4]})); for (int i13=0;i13<3;i13++) begin m6[1][3:0] = 4'(((a[0] ? t9 : m2[2]) | m7[0])); end end else begin t9[7:4] = 4'(m7[2]); m7[1][2] = 1'(m1[1]); for (int i14=0;i14<3;i14++) begin m7[0][3:0] = 4'((8'hb1 + m6[0])); t10 = 8'(m2[2]); m6[1] = 8'(m7[0]); end end m7[2] = t9; end
always_ff @(posedge clk) m15[0] <= (a[4] ? (m2[2] & m2[1]) : (m2[2] ^ m2[0]));
always_ff @(posedge clk) m15[1] <= m1[1];
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m6[0];
assign o6 = m6[1];
assign o7 = m7[0];
assign o8 = m7[1];
assign o9 = m7[2];
assign o10 = m15[0];
assign o11 = m15[1];
endmodule

//C clk=2@0
module c736000010(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [3];
logic [7:0] m2 [2];
always_comb begin m1[0] = 8'he8; m1[1] = a; m1[2] = ({b[3:0],b[7:4]} ^ (8'h0f ^ 8'h0d)); m1[0] = m1[0]; m1[0] = 8'(b); end
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = ({m2[0][3:0],m2[0][7:4]} + m2[0]); t4 = ((a - a) | m1[0]); m2[0] = 8'(((t3 > 8'ha0) ? (m2[0] & t4) : b)); t4 = 8'((b[3] ? (8'h09 + m2[1]) : (m1[2] ^ m2[0]))); m2[0] = 8'(t4); if (a[0]) begin m2[1] = 8'(m2[0]); if (t4[6]) begin t3 = 8'(m1[2]); end end else begin /*verilator unroll_disable*/ for (int i5=0;i5<3;i5++) begin m2[1] = 8'(b); m2[1][3:0] = 4'(m2[1]); t3 = 8'(((a & t3) - (t3 - t4))); end if (s) begin t3[2] = 1'(((m1[1] + t3) | (m2[1] & t4))); m2[1][3:0] = 4'(m2[1]); end else begin m2[0] = 8'(t4); end end m2[0] = t3; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
endmodule

//C clk=2@0
module c736000011(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8);
logic [7:0] m1 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [2];
logic [7:0] m3 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m4_t; m4_t m4 [2];
always_comb begin m1[0] = ({a[3:0],a[7:4]} & (8'ha1 & b)); m1[1] = {b[3:0],b[7:4]}; m1[1] = m1[0]; m1[1] = 8'(((m1[1] & m1[0]) - ((b > 8'had) ? m1[1] : m1[0]))); m1[1] = 8'((m1[1] | m1[0])); end
always_comb begin m2[0] = ({m1[0][3:0],m1[0][7:4]} - {m1[1][3:0],m1[1][7:4]}); m2[1] = a; m2[1] = 8'(((a - m2[1]) | m1[1])); m2[0] = 8'((a ^ m2[0])); if (a[0]) begin m2[0] = ((m1[1] & m2[1]) ^ {m2[1][3:0],m2[1][7:4]}); m2[0][3:0] = 4'(8'hd4); if (a[0]) begin m2[1] = 8'((m1[0][4] ? 8'hbc : (b ^ m2[1]))); end end else begin m2[0] = 8'(m1[0]); if (s) begin m2[1][7:4] = 4'(({m2[0][3:0],m2[0][7:4]} | (a & m1[1]))); m2[0][7:4] = 4'(m2[0]); m2[0][2] = 1'(m1[0]); end end end
always_latch begin if (s) m3[0] = ((m1[1] & m1[1]) + m1[0]); if (b[1]) m3[1] = (((m1[0] > 8'hfd) ? m1[0] : 8'hb8) ^ (m2[0] | m1[0])); if (b[1]) m3[2] = m1[1]; end
always_ff @(posedge clk) begin logic [7:0] t5, t6; t5 = (s ? (a - m2[1]) : (m3[2] ^ m3[1])); t6 = m2[1]; t6 = 8'(t5); m4[0][2] <= 1'((a[0] ? (t5 & m3[0]) : (t6 ^ m4[0]))); t6 = 8'((a[0] ? t5 : (8'h72 | b))); if (s) begin if (s) begin t5[2] = 1'(m4[1]); m4[1][7:4] <= 4'(((m4[0][4] ? m2[1] : m4[1]) + (m3[2] - m3[0]))); m4[0][7:4] <= 4'(((t6 > 8'hd8) ? (m3[0] - t5) : {m3[0][3:0],m3[0][7:4]})); end t5 = 8'(t5); end else begin m4[0][3:0] <= 4'(((t6 | t5) + (m4[1] | m4[1]))); if (s) begin m4[0][2] <= 1'(((a[0] ? m4[0] : t6) | (s ? b : m3[2]))); t5 = 8'((m4[0] + (m1[0] & t6))); t5[2] = 1'(((a[0] ? m3[0] : t5) + m4[0])); end else begin t6[2] = 1'({m1[1][3:0],m1[1][7:4]}); m4[0][2] <= 1'({m4[1][3:0],m4[1][7:4]}); m4[1][2] <= 1'((a[0] ? {m2[0][3:0],m2[0][7:4]} : (m3[2] - m1[0]))); end for (int i7=0;i7<cnt;i7++) begin m4[0][7:4] <= 4'(m4[1]); m4[0][7:4] <= 4'(m2[1]); m4[0][3:0] <= 4'(((m1[0] - m1[1]) | (t6 - m4[1]))); end end m4[1][3:0] <= 4'(m3[0]); for (int i8=0;i8<3;i8++) begin m4[0] <= 8'({m4[1][3:0],m4[1][7:4]}); m4[0] <= 8'(8'h0e); end m4[1] <= t5; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m3[0];
assign o5 = m3[1];
assign o6 = m3[2];
assign o7 = m4[0];
assign o8 = m4[1];
endmodule

//C clk=2@0
module c736000012(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8);
logic [7:0] m1 [3];
logic [7:0] m2 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m3_t; m3_t m3 [4];
always_comb begin m1[0] = ((a - a) - (8'ha6 - 8'h02)); m1[1] = ((a + b) ^ {b[3:0],b[7:4]}); m1[2] = b; m1[0] = m1[1]; end
always_latch begin if (b[1]) m2[0] = m1[1]; if (a[0]) m2[1] = (m1[1] + (b[3] ? m1[1] : 8'hc1)); end
always_ff @(posedge clk) if (s) m3[0][3:0] <= 4'((a + 8'h3b)); else m3[0][7:4] <= 4'(((m1[0] - m2[1]) ^ (8'he0 & m2[0])));
always_ff @(posedge clk) if (m1[0][5]) m3[1][3:0] <= 4'((a[0] ? (b ^ m1[1]) : (m1[2] & m1[0]))); else m3[1][7:4] <= 4'({a[3:0],a[7:4]});
always_ff @(posedge clk) m3[2] <= ((m2[0] ^ b) & m2[0]);
always_ff @(posedge clk) m3[3] <= 8'hb3;
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m3[0];
assign o6 = m3[1];
assign o7 = m3[2];
assign o8 = m3[3];
endmodule

//C clk=2@0
module c736000013(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8);
logic [7:0] m1 [3];
logic [7:0] m2 [2];
logic [7:0] m3 [4];
function automatic logic [7:0] f4(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[1] : f4(n-2'd1, x + m2[1]); endfunction
always_comb begin m1[0] = (a[0] ? b : (a ^ b)); m1[1] = (a[0] ? (a | a) : (b[5] ? 8'h2b : 8'h2a)); m1[2] = a; m1[2] = {m1[1][3:0],m1[1][7:4]}; m1[0][7:4] = 4'(((m1[1] & m1[0]) & (b ^ m1[2]))); m1[2][7:4] = 4'(({m1[0][3:0],m1[0][7:4]} ^ 8'h17)); end
always_ff @(posedge clk) begin logic [7:0] t5, t6; t5 = m1[2]; t6 = (m1[1] + m3[1]); if (a[0]) begin t5[7:4] = 4'({t6[3:0],t6[7:4]}); t6 = 8'(((8'h19 & m3[2]) & (m1[2] ^ m3[2]))); t6[2] = 1'(((m3[1] ^ a) - (m1[0] - b))); end else begin t5 = 8'(b); for (int i7=0;i7<3;i7++) begin m2[1][3:0] = 4'(((m2[0] & m2[1]) + {m1[1][3:0],m1[1][7:4]})); t5 = 8'(m3[0]); m2[0] = 8'((m3[2] & m3[3])); end end for (int i8=0;i8<cnt;i8++) begin t5 = 8'(((m1[1] + m3[0]) | m1[0])); end t5[7:4] = 4'(((m2[0] | 8'hdb) - m2[1])); for (int i9=0;i9<cnt;i9++) begin t6[7:4] = 4'(m2[1]); end m2[0] = t6; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m3[0];
assign o6 = m3[1];
assign o7 = m3[2];
assign o8 = m3[3];
endmodule

//C clk=2@0
module c736000014(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7);
logic [7:0] m1 [2];
logic [7:0] m2 [4];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[3] : f3(n-2'd1, x + m2[2]); endfunction
logic [7:0] m8 [2];
always_comb begin m1[0] = ((b + 8'h2e) & (b ^ a)); m1[1] = b; m1[0] = 8'(a); m1[1][7:4] = 4'(m1[1]); m1[1][3:0] = 4'(((a[1] ? a : 8'ha4) | {b[3:0],b[7:4]})); end
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = {m1[1][3:0],m1[1][7:4]}; t5 = m2[0]; /*verilator unroll_disable*/ for (int i6=0;i6<3;i6++) begin m2[0] <= 8'(({m2[0][3:0],m2[0][7:4]} ^ (a + m2[3]))); m2[0][7:4] <= 4'(t4); end for (int i7=0;i7<3;i7++) begin t4 = 8'({m2[2][3:0],m2[2][7:4]}); end m2[2] <= 8'((m2[2] ^ (m1[0] & m2[3]))); m2[1][3:0] <= 4'((8'ha2 ^ m2[0])); m2[3] <= t4; end
always_ff @(posedge clk) begin logic [7:0] t9, t10; t9 = (a[0] ? (s ? a : a) : (b + b)); t10 = a; t9[2] = 1'(((m8[0] & t10) & (m1[1] - b))); m8[1][2] = 1'(m2[1]); t9 = 8'((b[3] ? m1[1] : (m2[2] & m1[0]))); t9[7:4] = 4'(t10); m8[1][3:0] = 4'(m1[0]); m8[1] = t10; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
assign o6 = m8[0];
assign o7 = m8[1];
endmodule

//C clk=2@0
module c736000015(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5);
logic [7:0] m1 [2];
function automatic logic [7:0] f2(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m1[0] : f2(n-2'd1, x + m1[1]); endfunction
typedef struct packed {logic [2:0] h; logic [4:0] l;} m6_t; m6_t m6 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m7_t; m7_t m7 [2];
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = ((s ? m1[1] : b) | {b[3:0],b[7:4]}); t4 = (a + 8'hf9); for (int i5=0;i5<cnt;i5++) begin m1[1][3:0] = 4'(m1[0]); m1[1][2] = 1'(t3); end m1[0] = 8'(((a[0] ? m1[1] : m1[0]) + m1[1])); m1[0] = t4; end
always_ff @(posedge clk) m6[0] <= ((8'h95 ^ b) + (b - b));
always_ff @(posedge clk) m6[1] <= 8'h44;
always_comb begin m7[0] = (b | (8'h78 - m6[0])); m7[1] = b; m7[1][2] = 1'(m7[0]); if (a[0]) begin m7[0][2] = 1'(m7[0]); end else begin m7[1] = 8'(((m7[0] - b) + (m7[1] | a))); end end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m6[0];
assign o3 = m6[1];
assign o4 = m7[0];
assign o5 = m7[1];
endmodule

//C clk=2@0
module c736000017(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [2];
logic [7:0] m2 [3];
always_comb begin m1[0] = ((b ^ 8'h4a) ^ {b[3:0],b[7:4]}); m1[1] = a; m1[1] = 8'(((m1[1] > 8'hda) ? m1[1] : (m1[0] ^ m1[1]))); m1[1][2] = 1'((b[3] ? (m1[1] ^ a) : b)); end
always_ff @(posedge clk) if (s) m2 <= '{default:0}; else begin logic [7:0] t3, t4; t3 = m1[0]; t4 = (m2[1] & (m2[1] | m2[2])); for (int i5=0;i5<cnt;i5++) begin t4 = 8'(((a ^ m2[1]) + (m2[2] + 8'hac))); m2[1] <= 8'({t3[3:0],t3[7:4]}); m2[2][7:4] <= 4'((m1[0][1] ? {a[3:0],a[7:4]} : b)); end t4[2] = 1'(((t3 | m2[0]) | m2[0])); t3 = 8'(((m2[1] - m2[1]) ^ m2[2])); m2[2][3:0] <= 4'(t4); if (b[3]) begin t4 = {m2[1][3:0],m2[1][7:4]}; end m2[1] <= t3; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
endmodule

//C clk=2@0
module c736000020(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15, output logic [7:0] o16, output logic [7:0] o17);
logic [7:0] m1 [2];
logic [7:0] m2 [4];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[3] : f3(n-2'd1, x + m1[1]); endfunction
typedef struct packed {logic [2:0] h; logic [4:0] l;} m7_t; m7_t m7 [3];
logic [7:0] m8 [3];
logic [7:0] m11 [4];
logic [7:0] m12 [2];
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = m1[0]; t5 = {m2[3][3:0],m2[3][7:4]}; t5[7:4] = 4'(t5); if (s) begin m2[3][3:0] <= 4'((m2[2] & {b[3:0],b[7:4]})); end else begin if (a[7]) begin m2[3][3:0] <= 4'(((t4 | a) ^ t4)); t4[3:0] = 4'(({m2[1][3:0],m2[1][7:4]} + (m2[0] + m2[3]))); end if ((t4 > 8'h22)) begin m2[1][7:4] <= 4'((b[3] ? (t4 + m1[0]) : m2[2])); end end t5 = 8'(({m2[2][3:0],m2[2][7:4]} ^ m1[1])); for (int i6=0;i6<3;i6++) begin t4 = 8'(t5); m2[3] <= 8'(m2[3]); t4[2] = 1'(m1[0]); end m1[1] <= t4; end
always_comb begin m7[0] = {m2[1][3:0],m2[1][7:4]}; m7[1] = a; m7[2] = ((m1[1] & m1[1]) - a); m7[1][7:4] = 4'(m2[0]); m7[0] = 8'((s ? (m1[1] + m7[2]) : (b[3] ? m7[1] : m2[2]))); end
always_ff @(posedge clk) begin logic [7:0] t9, t10; t9 = a; t10 = a; t10[7:4] = 4'((t9 - (m8[1] & m8[0]))); if ((m8[2] > 8'h77)) begin m8[2][3:0] <= 4'(t9); end t9 = 8'(((b - 8'h0f) ^ (m2[3] & t9))); m8[0][3:0] <= 4'({m8[0][3:0],m8[0][7:4]}); m8[1] <= t9; end
always_ff @(posedge clk) begin logic [7:0] t13, t14; t13 = m12[1]; t14 = m1[0]; m12[1][2] <= 1'(m7[0]); t13[2] = 1'(((8'h7a - t14) - (m12[0] | m11[0]))); t13 = 8'(m8[0]); t13 = ((m11[3] ^ m2[1]) + ((m11[2] > 8'h91) ? m12[1] : m12[0])); m11[2] <= t13; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
assign o6 = m7[0];
assign o7 = m7[1];
assign o8 = m7[2];
assign o9 = m8[0];
assign o10 = m8[1];
assign o11 = m8[2];
assign o12 = m11[0];
assign o13 = m11[1];
assign o14 = m11[2];
assign o15 = m11[3];
assign o16 = m12[0];
assign o17 = m12[1];
endmodule

//C clk=2@0
module c736000024(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15);
logic [7:0] m1 [4];
logic [7:0] m2 [3];
logic [7:0] m5 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m6_t; m6_t m6 [3];
logic [7:0] m7 [3];
always_ff @(posedge clk) if (s) m2 <= '{default:0}; else begin logic [7:0] t3, t4; t3 = (b + ((m1[0] > 8'hb9) ? m2[2] : b)); t4 = m2[2]; m1[3][3:0] <= 4'(({m1[1][3:0],m1[1][7:4]} + (m1[1] + a))); m2[1] <= 8'(m2[1]); m2[2] <= 8'((m2[2] | m1[2])); m2[0] <= t3; end
always_ff @(posedge clk) m5[0] <= m1[0];
always_ff @(posedge clk) m5[1] <= ((m1[1] - m1[2]) + (m2[1] & m1[0]));
always_ff @(posedge clk) m5[2] <= m2[2];
always_comb begin m6[0] = m1[0]; m6[1] = m1[2]; m6[2] = ((m1[0] > 8'h67) ? (m2[1] & m2[1]) : (m1[3] - m5[0])); if ((b > 8'h5d)) begin if (a[0]) begin m6[1][3:0] = 4'({m2[2][3:0],m2[2][7:4]}); end m6[0] = 8'((m5[0][3] ? (m2[0] & b) : (b - m5[0]))); end m6[2] = 8'((s ? (m5[1][6] ? m2[1] : 8'h0b) : (b[3] ? m2[0] : m6[1]))); if (s) begin m6[2][7:4] = 4'(m1[3]); end end
always_latch begin if (b[1]) m7[0] = a; if (a[0]) m7[1] = ((m5[0] | m6[0]) ^ m6[0]); if (a[0]) m7[2] = m5[1]; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
assign o7 = m5[0];
assign o8 = m5[1];
assign o9 = m5[2];
assign o10 = m6[0];
assign o11 = m6[1];
assign o12 = m6[2];
assign o13 = m7[0];
assign o14 = m7[1];
assign o15 = m7[2];
endmodule

//C clk=2@0
module c736000025(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [3];
logic [7:0] m2 [2];
always_comb begin m1[0] = (8'hf0 ^ (8'h87 ^ a)); m1[1] = (a ^ (8'hc0 | 8'h47)); m1[2] = ((b ^ b) + (b[3] ? 8'h8e : 8'hcf)); if (s) begin m1[2] = 8'(8'h4e); m1[2][3:0] = 4'(((a + m1[2]) | m1[1])); m1[0] = 8'(m1[2]); end m1[1] = ((a[4] ? 8'hcd : m1[2]) | m1[1]); end
always_comb begin m2[0] = m1[0]; m2[1] = m1[0]; m2[1] = {m2[1][3:0],m2[1][7:4]}; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
endmodule

//C clk=2@0
module c736000026(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
always_comb begin m1[0] = b; m1[1] = b; m1[2] = 8'h83; if ((m1[1] > 8'h2c)) begin m1[1][3:0] = 4'(8'haf); end end
always_ff @(posedge clk) if (b[3]) m2[0][3:0] <= 4'(m1[2]); else m2[0][7:4] <= 4'(((a - m1[0]) | (a & 8'h06)));
always_ff @(posedge clk) m2[1] <= (m1[0] - (b | 8'hb8));
always_ff @(posedge clk) if ((a > 8'haa)) m2[2][3:0] <= 4'(a); else m2[2][7:4] <= 4'(a);
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m2[2];
endmodule

//C clk=2@0
module c736000027(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5);
logic [7:0] m1 [2];
logic [7:0] m2 [4];
always_ff @(posedge clk) if (s) m1[0][3:0] <= 4'((b & (8'h19 | 8'h8d))); else m1[0][7:4] <= 4'(((b | b) | a));
always_ff @(posedge clk) if (b[3]) m1[1][3:0] <= 4'((a[0] ? a : {a[3:0],a[7:4]})); else m1[1][7:4] <= 4'((b | (b | b)));
always_latch begin if (s) m2[0] = ((b - m1[1]) ^ m1[1]); if (a[0]) m2[1] = (m1[1] & b); if (b[1]) m2[2] = (b[3] ? (a ^ 8'h1c) : (8'h31 + m1[1])); if (s) m2[3] = a; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
endmodule

//C clk=2@0
module c736000028(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8);
logic [7:0] m1 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m3_t; m3_t m3 [3];
always_comb begin m1[0] = a; m1[1] = 8'h1f; m1[0][3:0] = 4'((8'hab & (m1[0] & m1[1]))); m1[1] = 8'((a[0] ? (8'h8a & m1[1]) : m1[0])); if (m1[1][3]) begin m1[1][7:4] = 4'(((a[0] ? b : a) ^ a)); m1[1] = 8'({m1[0][3:0],m1[0][7:4]}); end else begin m1[0][2] = 1'(m1[1]); m1[1] = 8'(a); end end
always_latch begin if (b[1]) m2[0] = b; if (b[1]) m2[1] = (((m1[0] > 8'hde) ? 8'h8b : m1[0]) ^ (m1[1] & b)); if (s) m2[2] = 8'h72; if (s) m2[3] = ((b - a) ^ (a + b)); end
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = (8'h14 - (a[0] ? m1[0] : m1[0])); t5 = (m3[0] ^ (m2[1] - m2[0])); for (int i6=0;i6<3;i6++) begin m3[1] <= 8'(m3[0]); m3[1][7:4] <= 4'(t5); t4[3:0] = 4'(((t4 > 8'h10) ? ((t4 > 8'h0c) ? m2[3] : t5) : (b[3] ? m3[1] : 8'h3f))); end if (m1[1][5]) begin m3[1][2] <= 1'((m1[1][6] ? (a[0] ? m3[1] : m3[1]) : (s ? t5 : t5))); /*verilator unroll_disable*/ for (int i7=0;i7<3;i7++) begin t4[7:4] = 4'((m3[1][5] ? (8'h64 ^ m3[1]) : ((m2[0] > 8'hd5) ? t4 : m3[0]))); end m3[1][2] <= 1'(({m3[1][3:0],m3[1][7:4]} ^ {m2[0][3:0],m2[0][7:4]})); end m3[1] <= 8'(t4); t4 = ((m3[1] ^ t4) + (m3[0] ^ t4)); t5 = 8'((m1[0] + {m3[2][3:0],m3[2][7:4]})); m3[1] <= t5; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
assign o6 = m3[0];
assign o7 = m3[1];
assign o8 = m3[2];
endmodule

//C clk=2@0
module c736000029(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
logic [7:0] m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [2];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m1[3] : f3(n-2'd1, x + m1[0]); endfunction
typedef struct packed {logic [2:0] h; logic [4:0] l;} m6_t; m6_t m6 [3];
logic [7:0] m7 [3];
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = {m1[1][3:0],m1[1][7:4]}; t5 = ((m2[1] | 8'h70) & m1[3]); if (b[3]) begin if (a[0]) begin t5 = 8'(((m2[1] ^ t4) & m1[1])); m1[1] <= 8'(({m1[0][3:0],m1[0][7:4]} + (a[0] ? m1[2] : m2[0]))); end else begin m1[1] <= 8'((m1[1] ^ t4)); t4[2] = 1'((a - {m1[0][3:0],m1[0][7:4]})); end if (s) begin t4 = 8'(((m1[0] ^ t5) ^ (m1[1] & t4))); end else begin t5 = 8'(((m1[2] & m2[1]) ^ (m1[3] - m1[2]))); t5[2] = 1'(((t5 - t5) - m1[3])); m1[2] <= 8'(m1[1]); end t5 = 8'(m2[1]); end t4[2] = 1'(((b | m1[2]) | (t4 | a))); m1[3][7:4] <= 4'(m1[3]); m2[0] <= t5; end
always_ff @(posedge clk) if (b[3]) m6[0][3:0] <= 4'(((8'h2c + b) ^ (m2[0] - m1[2]))); else m6[0][7:4] <= 4'(8'hcd);
always_ff @(posedge clk) m6[1] <= {m1[0][3:0],m1[0][7:4]};
always_ff @(posedge clk) if ((m1[2] > 8'hdd)) m6[2][3:0] <= 4'(m1[1]); else m6[2][7:4] <= 4'(((m1[1] & m1[2]) ^ (m1[2] + 8'hf0)));
always_comb begin m7[0] = m6[0]; m7[1] = m1[1]; m7[2] = m1[1]; m7[1][3:0] = 4'((m7[0] | (m1[1] | m6[0]))); m7[1] = m6[2]; if (b[3]) begin m7[2][2] = 1'((b[3] ? m1[2] : (m6[1] ^ m6[2]))); m7[2] = ((m6[0] - m7[2]) - m1[2]); end else begin m7[1] = 8'(m7[1]); m7[2] = ((m1[2] & m2[0]) | {m7[2][3:0],m7[2][7:4]}); m7[1] = 8'((s ? (8'h1c - m7[0]) : m1[2])); end end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m6[0];
assign o7 = m6[1];
assign o8 = m6[2];
assign o9 = m7[0];
assign o10 = m7[1];
assign o11 = m7[2];
endmodule

//C clk=2@0
module c736000030(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10);
logic [7:0] m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
logic [7:0] m3 [4];
always_ff @(posedge clk) m1[0] <= ((b ^ 8'h99) ^ (a - a));
always_ff @(posedge clk) m1[1] <= a;
always_ff @(posedge clk) if (s) m1[2][3:0] <= 4'((a[6] ? b : (a & 8'he9))); else m1[2][7:4] <= 4'(((8'h72 & b) - 8'hec));
always_ff @(posedge clk) if ((a > 8'h9b)) m1[3][3:0] <= 4'(8'h5d); else m1[3][7:4] <= 4'(((a[0] ? b : 8'h55) ^ 8'h39));
always_comb begin m2[0] = a; m2[1] = ((m1[2] & m1[1]) ^ {m1[2][3:0],m1[2][7:4]}); m2[2] = (8'hae | {m1[3][3:0],m1[3][7:4]}); m2[0][7:4] = 4'(m2[1]); m2[2] = ((m2[1] & m1[2]) | m2[2]); m2[2][2] = 1'(8'h33); end
always_comb begin m3[0] = (m2[2] ^ (m2[1] | m1[3])); m3[1] = (b[3] ? (8'h08 - m1[3]) : (b[3] ? 8'h29 : m1[2])); m3[2] = ((m1[2] + a) + {m1[1][3:0],m1[1][7:4]}); m3[3] = m1[3]; m3[2] = m1[3]; if ((m1[1] > 8'h5a)) begin m3[3] = 8'((s ? (m3[1] | m2[2]) : (m2[2] ^ m3[3]))); m3[3][3:0] = 4'((s ? (a[0] ? b : m3[3]) : m3[1])); end else begin m3[0] = 8'((m3[1] + m3[3])); m3[2][2] = 1'(m3[0]); end m3[1][7:4] = 4'(m2[2]); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
assign o7 = m3[0];
assign o8 = m3[1];
assign o9 = m3[2];
assign o10 = m3[3];
endmodule

//C clk=2@0
module c736000031(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7);
logic [7:0] m1 [2];
logic [7:0] m5 [3];
logic [7:0] m6 [3];
always_ff @(posedge clk) if (s) m1 <= '{default:0}; else begin logic [7:0] t2, t3; t2 = m1[0]; t3 = ((8'h40 ^ m1[1]) | {a[3:0],a[7:4]}); for (int i4=0;i4<cnt;i4++) begin t2 = 8'(((a[0] ? m1[1] : m1[1]) | m1[1])); t3 = 8'(m1[0]); end m1[1] <= 8'((t3 + m1[1])); if ((t2 > 8'h7a)) begin if ((m1[1] > 8'he4)) begin t2 = 8'(((b ^ m1[0]) + {t3[3:0],t3[7:4]})); t2 = 8'(((t2 + t3) | (m1[1][1] ? m1[0] : a))); t2[2] = 1'(((t3 - 8'h12) + (m1[1] + m1[1]))); end else begin m1[1][7:4] <= 4'(t2); m1[1] <= 8'(t2); end m1[1] <= ((t3[3] ? m1[0] : m1[0]) - (8'he2 - m1[0])); t3[7:4] = 4'((t3 + (t2 + b))); end t2[2] = 1'(m1[1]); m1[0] <= t3; end
always_comb begin m5[0] = (a - (m1[0] | 8'h1e)); m5[1] = (s ? (b ^ m1[0]) : (m1[1] - b)); m5[2] = {m1[1][3:0],m1[1][7:4]}; m5[0] = 8'((b[3] ? m5[2] : {m5[0][3:0],m5[0][7:4]})); end
always_comb begin m6[0] = (m5[1] & (a[0] ? m1[0] : 8'hc2)); m6[1] = ((m1[1] ^ 8'h00) | 8'ha1); m6[2] = 8'he7; m6[0] = m1[0]; if (m5[0][4]) begin m6[1] = 8'(((m5[2] ^ b) ^ {m6[2][3:0],m6[2][7:4]})); end else begin m6[2][7:4] = 4'(m6[1]); m6[2] = 8'({b[3:0],b[7:4]}); if (b[3]) begin m6[0][7:4] = 4'(b); m6[2][7:4] = 4'((a[0] ? (m6[2] & 8'h9e) : m6[2])); m6[1] = 8'(m6[1]); end else begin m6[0][2] = 1'({m6[2][3:0],m6[2][7:4]}); end end if (m6[2][7]) begin if (m6[2][4]) begin m6[1][2] = 1'(((m6[0] - m5[0]) - m6[0])); m6[2] = 8'((m5[1] & {m5[1][3:0],m5[1][7:4]})); end m6[0] = (m6[0] ^ ((a > 8'h08) ? m5[1] : m6[2])); if (a[0]) begin m6[1][7:4] = 4'((m6[2] - m5[2])); end else begin m6[0] = 8'(m6[2]); m6[2] = 8'((((m6[1] > 8'h51) ? m6[2] : m6[1]) & (m5[0] & m5[1]))); m6[0] = 8'(m6[1]); end end else begin m6[1][2] = 1'(m6[2]); m6[0] = 8'hd8; if (s) begin m6[1][7:4] = 4'((b[3] ? (m6[0] ^ m6[0]) : (b[3] ? m6[1] : 8'h5b))); end else begin m6[0][2] = 1'(b); m6[2][7:4] = 4'(((8'had & m6[0]) & {m6[2][3:0],m6[2][7:4]})); end end end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m5[0];
assign o3 = m5[1];
assign o4 = m5[2];
assign o5 = m6[0];
assign o6 = m6[1];
assign o7 = m6[2];
endmodule

//C clk=2@0
module c736000032(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15, output logic [7:0] o16, output logic [7:0] o17);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
logic [7:0] m8 [2];
logic [7:0] m9 [4];
logic [7:0] m13 [2];
logic [7:0] m14 [3];
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = (s ? b : m2[2]); t4 = 8'h08; /*verilator unroll_disable*/ for (int i5=0;i5<3;i5++) begin t3[2] = 1'({a[3:0],a[7:4]}); m1[2] <= 8'((m2[2] | 8'hee)); m2[1] <= 8'(m2[0]); end for (int i6=0;i6<3;i6++) begin m1[0][3:0] <= 4'(m2[0]); end m1[2] <= 8'(((m1[2] + m1[3]) & m1[3])); if (a[0]) begin if (b[5]) begin m1[2][3:0] <= 4'((t4[1] ? (a - 8'hd4) : (m1[3] + m2[0]))); t3 = 8'(t4); t3 = 8'((b & (t3 & m1[2]))); end end else begin m2[0][2] <= 1'((m1[1] | (m2[1][1] ? m2[2] : t3))); /*verilator unroll_disable*/ for (int i7=0;i7<3;i7++) begin t3[2] = 1'(m2[2]); m1[3][2] <= 1'(t3); end end m2[0] <= t4; end
always_ff @(posedge clk) if (s) m9 <= '{default:0}; else begin logic [7:0] t10, t11; t10 = m9[0]; t11 = (s ? m9[1] : (m8[0] ^ m9[1])); m9[0][2] <= 1'(((m9[2] ^ 8'h4b) & (m2[2] | m9[2]))); t10[2] = 1'(((8'h21 + m2[2]) + (m2[0] | m8[1]))); if (s) begin m9[0] <= 8'(((a[0] ? m9[2] : m8[0]) | (b ^ t11))); m9[3] <= 8'(m9[0]); t11 = 8'((m9[2] ^ (m8[0] + t11))); end else begin for (int i12=0;i12<3;i12++) begin m8[0] <= 8'(({m8[1][3:0],m8[1][7:4]} | (t10 + t11))); end end m9[2] <= t11; end
always_comb begin m13[0] = (m1[2] - a); m13[1] = (m1[2] - m9[3]); m13[0][7:4] = 4'(({m13[1][3:0],m13[1][7:4]} - (m8[0] & m9[0]))); end
always_ff @(posedge clk) begin logic [7:0] t15, t16; t15 = (m1[1] + (b - m13[1])); t16 = (m9[0] & m14[0]); /*verilator unroll_disable*/ for (int i17=0;i17<3;i17++) begin t16 = 8'(((m9[3] + a) & (b[3] ? t15 : m8[0]))); m14[0][2] = 1'(m9[3]); end if (m2[0][3]) begin t16 = 8'((s ? (m14[1] - b) : m14[1])); m14[2][2] = 1'(({m2[1][3:0],m2[1][7:4]} ^ (m1[0] | m14[1]))); m14[0] = 8'(({t15[3:0],t15[7:4]} | m14[1])); end else begin m14[1][3:0] = 4'((s ? (m1[0] - 8'hb4) : {m2[1][3:0],m2[1][7:4]})); end if (a[0]) begin m14[2][3:0] = 4'(8'hb5); m14[2] = 8'({m14[0][3:0],m14[0][7:4]}); end else begin t15[2] = 1'({m8[0][3:0],m8[0][7:4]}); m14[1] = 8'(t15); end t16 = 8'(((b[3] ? t16 : m1[0]) ^ m2[1])); m14[1] = t16; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
assign o7 = m8[0];
assign o8 = m8[1];
assign o9 = m9[0];
assign o10 = m9[1];
assign o11 = m9[2];
assign o12 = m9[3];
assign o13 = m13[0];
assign o14 = m13[1];
assign o15 = m14[0];
assign o16 = m14[1];
assign o17 = m14[2];
endmodule

//C clk=2@0
module c736000033(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15, output logic [7:0] o16, output logic [7:0] o17, output logic [7:0] o18, output logic [7:0] o19, output logic [7:0] o20);
logic [7:0] m1 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
logic [7:0] m3 [4];
function automatic logic [7:0] f4(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[1] : f4(n-2'd1, x + m2[2]); endfunction
logic [7:0] m9 [3];
logic [7:0] m10 [4];
logic [7:0] m14 [4];
always_ff @(posedge clk) m1[0] <= {a[3:0],a[7:4]};
always_ff @(posedge clk) m1[1] <= (8'ha9 | a);
always_ff @(posedge clk) m1[2] <= (b ^ b);
always_ff @(posedge clk) begin logic [7:0] t5, t6; t5 = m1[2]; t6 = ((m2[1] > 8'h2d) ? {m2[2][3:0],m2[2][7:4]} : m3[0]); for (int i7=0;i7<cnt;i7++) begin t6[3:0] = 4'({m3[1][3:0],m3[1][7:4]}); m2[0][7:4] = 4'(t5); m3[0] = 8'(a); end if (a[0]) begin m3[3] = 8'((b[3] ? {m3[2][3:0],m3[2][7:4]} : m3[0])); t5[2] = 1'((a[0] ? (m1[2] - b) : m1[1])); end t6[2] = 1'((m2[0] ^ (m3[3] & m1[1]))); for (int i8=0;i8<3;i8++) begin m3[3] = 8'({m3[1][3:0],m3[1][7:4]}); end m3[2] = t5; end
always_ff @(posedge clk) begin logic [7:0] t11, t12; t11 = {m10[0][3:0],m10[0][7:4]}; t12 = 8'h78; /*verilator unroll_disable*/ for (int i13=0;i13<3;i13++) begin m9[2][3:0] <= 4'(({t12[3:0],t12[7:4]} & (m1[0] ^ m1[2]))); m9[1] <= 8'(((b + m10[2]) + ((t12 > 8'h4d) ? m10[1] : m10[1]))); m10[2] <= 8'(((m10[0] & m9[2]) | m10[1])); end m9[2][3:0] <= 4'(m10[2]); m9[2] <= t11; end
always_comb begin m14[0] = (m1[0] + (m9[1] - m9[0])); m14[1] = 8'hec; m14[2] = m1[0]; m14[3] = m10[3]; m14[2][7:4] = 4'((m1[0] ^ (m14[3] | m9[1]))); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m2[2];
assign o6 = m3[0];
assign o7 = m3[1];
assign o8 = m3[2];
assign o9 = m3[3];
assign o10 = m9[0];
assign o11 = m9[1];
assign o12 = m9[2];
assign o13 = m10[0];
assign o14 = m10[1];
assign o15 = m10[2];
assign o16 = m10[3];
assign o17 = m14[0];
assign o18 = m14[1];
assign o19 = m14[2];
assign o20 = m14[3];
endmodule

//C clk=2@0
module c736000039(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [3];
logic [7:0] m2 [2];
logic [7:0] m3 [4];
function automatic logic [7:0] f4(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m3[2] : f4(n-2'd1, x + m3[3]); endfunction
logic [7:0] m8 [4];
always_latch begin if (s) m1[0] = ((8'hce & a) & (8'h1c & b)); if (b[1]) m1[1] = {a[3:0],a[7:4]}; if (s) m1[2] = ((b + 8'h88) + (a ^ b)); end
always_ff @(posedge clk) begin logic [7:0] t5, t6; t5 = ((m3[3] ^ m1[2]) ^ (m1[0] - m2[0])); t6 = b; m3[3][3:0] <= 4'((m3[1] ^ (m3[3] + m2[0]))); t6[3:0] = 4'(8'hf0); for (int i7=0;i7<3;i7++) begin t5 = 8'(((m3[3] - t5) & a)); m3[2][3:0] <= 4'((t6 & ((m3[2] > 8'h27) ? m3[2] : t6))); t5 = 8'({m1[1][3:0],m1[1][7:4]}); end m2[0] <= t6; end
always_comb begin m8[0] = ((m3[3] + 8'hda) + m3[1]); m8[1] = (b | (8'h87 - m3[1])); m8[2] = {m2[1][3:0],m2[1][7:4]}; m8[3] = (b[3] ? (m1[2] ^ m3[2]) : (b & m1[0])); if (b[3]) begin m8[3] = 8'(((b ^ b) & (m3[1] ^ m1[1]))); m8[0] = 8'((b[3] ? (m3[2] & m8[0]) : {m3[0][3:0],m3[0][7:4]})); m8[1][3:0] = 4'(m8[1]); end else begin m8[1][2] = 1'(((m8[0] | m8[1]) ^ {m8[2][3:0],m8[2][7:4]})); m8[3][2] = 1'((m3[3] | (b + m8[2]))); m8[1][7:4] = 4'((m3[2][6] ? m1[2] : m8[2])); end m8[1] = 8'(m3[2]); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m3[0];
assign o6 = m3[1];
assign o7 = m3[2];
assign o8 = m3[3];
assign o9 = m8[0];
assign o10 = m8[1];
assign o11 = m8[2];
assign o12 = m8[3];
endmodule

//C clk=2@0
module c736000040(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13);
logic [7:0] m1 [2];
logic [7:0] m2 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m5_t; m5_t m5 [3];
logic [7:0] m6 [3];
logic [7:0] m9 [3];
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = (((m2[0] > 8'ha9) ? 8'h96 : m2[0]) - ((m2[1] > 8'h1a) ? m2[0] : m2[2])); t4 = (s ? {m2[1][3:0],m2[1][7:4]} : (m1[0] | m2[1])); m2[2] <= 8'({m1[0][3:0],m1[0][7:4]}); t4[7:4] = 4'(a); t4 = (m2[1][5] ? t4 : m2[2]); t3[3:0] = 4'(m1[1]); m2[0] <= t3; end
always_comb begin m5[0] = ((8'h4e & m2[0]) & (8'h2e - b)); m5[1] = m1[0]; m5[2] = m1[0]; m5[1][3:0] = 4'({m5[2][3:0],m5[2][7:4]}); m5[2] = a; m5[0] = 8'(m5[0]); end
always_ff @(posedge clk) begin logic [7:0] t7, t8; t7 = (m6[2] + m2[0]); t8 = m6[2]; m6[1] = 8'((m1[1][7] ? m1[0] : m5[2])); m6[1] = ((t7 - m1[0]) - t8); t8 = (m5[2] | m6[0]); m6[0] = 8'(m1[1]); if (m5[0][3]) begin m6[0][3:0] = 4'(m5[2]); t8 = ((t7 | m6[1]) & (m6[2] ^ m5[0])); m6[0] = 8'(m2[2]); end m6[2] = t8; end
always_comb begin m9[0] = m2[2]; m9[1] = ((8'h0e & m2[1]) - (m5[1] | m1[0])); m9[2] = (m2[2][6] ? (m1[1] ^ m5[1]) : m1[1]); m9[2] = 8'((m9[1] - {m2[0][3:0],m2[0][7:4]})); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m5[0];
assign o6 = m5[1];
assign o7 = m5[2];
assign o8 = m6[0];
assign o9 = m6[1];
assign o10 = m6[2];
assign o11 = m9[0];
assign o12 = m9[1];
assign o13 = m9[2];
endmodule

//C clk=2@0
module c736000041(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9);
logic [7:0] m1 [4];
logic [7:0] m5 [2];
logic [7:0] m6 [2];
logic [7:0] m7 [2];
always_ff @(posedge clk) if (s) m1 <= '{default:0}; else begin logic [7:0] t2, t3; t2 = ({m1[2][3:0],m1[2][7:4]} + m1[2]); t3 = ((a + m1[0]) + (m1[3] ^ m1[3])); t2[3:0] = 4'((m1[3][3] ? a : (b ^ m1[3]))); m1[0] <= m1[0]; if (s) begin t2 = 8'(b); t3 = 8'(m1[0]); end else begin if ((t2 > 8'h6c)) begin m1[0] <= 8'(t3); end else begin m1[3] <= 8'((b ^ {a[3:0],a[7:4]})); end t2[2] = 1'(t2); end if (b[3]) begin m1[0][3:0] <= 4'(t3); end else begin /*verilator unroll_disable*/ for (int i4=0;i4<3;i4++) begin m1[3] <= 8'(m1[3]); t2 = 8'((((m1[2] > 8'h7b) ? m1[1] : m1[3]) ^ a)); m1[2][7:4] <= 4'(((m1[3] - b) & t3)); end end t3[2] = 1'(t3); m1[2] <= t3; end
always_comb begin m5[0] = ((8'hf8 + m1[0]) - {m1[1][3:0],m1[1][7:4]}); m5[1] = {a[3:0],a[7:4]}; m5[0] = m5[1]; m5[1] = m1[1]; end
always_ff @(posedge clk) begin logic [7:0] t8, t9; t8 = {m7[0][3:0],m7[0][7:4]}; t9 = m6[0]; for (int i10=0;i10<3;i10++) begin m7[1] = 8'(t8); t9[7:4] = 4'((m7[0] & {m6[1][3:0],m6[1][7:4]})); m7[0] = 8'(m7[0]); end if (a[6]) begin if (b[3]) begin m7[0][2] = 1'(((m1[1] - m5[0]) | m5[0])); t9[7:4] = 4'(m7[0]); end m6[0] = 8'(m1[0]); end else begin if (m5[0][4]) begin t9 = 8'((m1[1] ^ (t9 & 8'hd0))); t8 = 8'(((8'h72 | m6[0]) - m1[3])); end else begin m6[1][7:4] = 4'(((a ^ a) | b)); end t9 = 8'((m1[1] | (m7[0] ^ m6[0]))); m6[1][2] = 1'(m1[3]); end /*verilator unroll_disable*/ for (int i11=0;i11<3;i11++) begin t8 = 8'((m6[1] ^ (m1[3] + m1[2]))); m6[1] = 8'(m5[1]); m7[0][2] = 1'(t9); end m6[0] = t8; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m5[0];
assign o5 = m5[1];
assign o6 = m6[0];
assign o7 = m6[1];
assign o8 = m7[0];
assign o9 = m7[1];
endmodule

//C clk=2@0
module c736000042(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6);
logic [7:0] m1 [4];
logic [7:0] m2 [3];
always_ff @(posedge clk) if ((b > 8'h23)) m1[0][3:0] <= 4'((a | (a | 8'h8a))); else m1[0][7:4] <= 4'(a);
always_ff @(posedge clk) m1[1] <= 8'he4;
always_ff @(posedge clk) m1[2] <= ((a | a) + (8'h8c | b));
always_ff @(posedge clk) m1[3] <= (8'h7c - (a - 8'hfd));
always_ff @(posedge clk) m2[0] <= (m1[2] - {m1[2][3:0],m1[2][7:4]});
always_ff @(posedge clk) m2[1] <= ((b + m1[1]) | (8'haa + b));
always_ff @(posedge clk) m2[2] <= 8'h7a;
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
endmodule

//C clk=2@0
module c736000043(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15, output logic [7:0] o16, output logic [7:0] o17, output logic [7:0] o18);
logic [7:0] m1 [3];
function automatic logic [7:0] f2(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m1[2] : f2(n-2'd1, x + m1[0]); endfunction
typedef struct packed {logic [2:0] h; logic [4:0] l;} m5_t; m5_t m5 [4];
logic [7:0] m6 [4];
logic [7:0] m9 [4];
logic [7:0] m10 [4];
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = ((m1[1] + b) | (m1[2][5] ? m1[0] : m1[2])); t4 = m1[0]; m1[1][2] <= 1'(((m1[1] & t4) & (t4 + m1[1]))); if (b[3]) begin m1[2] <= 8'(m1[0]); m1[2][7:4] <= 4'(((t3 ^ m1[0]) + (t3 & m1[1]))); m1[2][2] <= 1'(t3); end m1[1][2] <= 1'({t4[3:0],t4[7:4]}); m1[0] <= t4; end
always_ff @(posedge clk) begin logic [7:0] t7, t8; t7 = {m5[3][3:0],m5[3][7:4]}; t8 = {m5[3][3:0],m5[3][7:4]}; m5[3] <= (m5[1] + (m6[0] ^ m5[2])); m6[0][7:4] <= 4'((t8 | {m1[0][3:0],m1[0][7:4]})); m5[3] <= 8'(m5[3]); if (s) begin t8 = 8'(m6[0]); m6[0][2] <= 1'(((m6[3] & m1[0]) + m6[2])); m5[0] <= 8'({b[3:0],b[7:4]}); end m6[3] <= t7; end
always_ff @(posedge clk) if (s) m10 <= '{default:0}; else begin logic [7:0] t11, t12; t11 = (m1[1] ^ (m9[1] - m9[3])); t12 = (a[0] ? m10[0] : b); if (m1[0][0]) begin m10[3][7:4] <= 4'(((m9[0][6] ? m10[2] : b) & m5[3])); t11[2] = 1'({m6[0][3:0],m6[0][7:4]}); t11 = 8'((m5[0] & (b[3] ? m9[3] : m10[0]))); end m9[2] <= 8'((m10[1] | m9[3])); if (s) begin if (m10[0][2]) begin t11 = 8'(((m9[3] > 8'h9a) ? (m9[1] ^ m5[3]) : (m9[2] ^ t12))); end else begin t11[7:4] = 4'((((m1[1] > 8'h6d) ? m9[0] : m9[2]) ^ (m10[2] | 8'h38))); t11 = 8'((m9[1] | m9[3])); m9[2] <= 8'(((m10[0] - t11) | {m5[2][3:0],m5[2][7:4]})); end t11[2] = 1'(({m6[0][3:0],m6[0][7:4]} - t11)); end else begin for (int i13=0;i13<cnt;i13++) begin t12[2] = 1'((m10[3] | (t12 + t11))); m9[0] <= 8'({m5[2][3:0],m5[2][7:4]}); m10[3][3:0] <= 4'(({m1[0][3:0],m1[0][7:4]} + (m1[2] & m10[3]))); end m9[1][3:0] <= 4'(((m9[2] + m9[0]) + m6[0])); end for (int i14=0;i14<cnt;i14++) begin m10[2][2] <= 1'({m10[1][3:0],m10[1][7:4]}); t11 = 8'(((m9[0] ^ t12) - (b[3] ? m6[1] : m9[0]))); end if ((m5[2] > 8'hd2)) begin for (int i15=0;i15<3;i15++) begin m9[0][7:4] <= 4'(m9[0]); m9[2][2] <= 1'((m5[2] & {m9[0][3:0],m9[0][7:4]})); m9[2] <= 8'(m6[0]); end m10[3] <= 8'((m10[2] | m5[1])); t12 = 8'((s ? (m6[0] & m10[2]) : (m9[1] + 8'hf0))); end m9[2] <= t12; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m5[0];
assign o4 = m5[1];
assign o5 = m5[2];
assign o6 = m5[3];
assign o7 = m6[0];
assign o8 = m6[1];
assign o9 = m6[2];
assign o10 = m6[3];
assign o11 = m9[0];
assign o12 = m9[1];
assign o13 = m9[2];
assign o14 = m9[3];
assign o15 = m10[0];
assign o16 = m10[1];
assign o17 = m10[2];
assign o18 = m10[3];
endmodule

//C clk=2@0
module c736000044(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [2];
logic [7:0] m2 [3];
always_comb begin m1[0] = b; m1[1] = ((b ^ b) + {a[3:0],a[7:4]}); if (b[3]) begin if (b[3]) begin m1[0] = 8'(((m1[0] | b) - m1[0])); m1[1] = 8'(((m1[1] | m1[1]) - m1[1])); m1[1][3:0] = 4'(a); end else begin m1[0][3:0] = 4'((m1[0] & (m1[0] & m1[1]))); end end else begin m1[1][3:0] = 4'(((m1[1] & 8'hb3) & a)); m1[0] = {m1[0][3:0],m1[0][7:4]}; m1[0][3:0] = 4'(m1[0]); end end
always_ff @(posedge clk) if (a[0]) m2[0][3:0] <= 4'({b[3:0],b[7:4]}); else m2[0][7:4] <= 4'(((m1[0] | b) + b));
always_ff @(posedge clk) m2[1] <= 8'hd6;
always_ff @(posedge clk) if (a[0]) m2[2][3:0] <= 4'(m1[0]); else m2[2][7:4] <= 4'({a[3:0],a[7:4]});
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
endmodule

//C clk=2@0
module c736000045(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15, output logic [7:0] o16, output logic [7:0] o17, output logic [7:0] o18, output logic [7:0] o19, output logic [7:0] o20, output logic [7:0] o21, output logic [7:0] o22);
logic [7:0] m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
logic [7:0] m6 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m7_t; m7_t m7 [3];
logic [7:0] m11 [4];
logic [7:0] m12 [3];
logic [7:0] m15 [3];
always_ff @(posedge clk) if (s) m1 <= '{default:0}; else begin logic [7:0] t3, t4; t3 = m1[1]; t4 = (m1[2] + m2[0]); t4[7:4] = 4'({m1[2][3:0],m1[2][7:4]}); t4 = (m1[1] ^ (m1[0] | t4)); if (s) begin m1[0][2] <= 1'((m1[3] + (m2[2] | m1[2]))); if (a[0]) begin t3[3:0] = 4'(({m1[2][3:0],m1[2][7:4]} | m1[0])); m2[2][3:0] <= 4'(t4); end else begin m2[2] <= 8'((m2[2] | a)); t4 = 8'((b[3] ? (m1[3] + m1[1]) : (s ? m1[1] : m1[1]))); end end else begin if (m1[1][3]) begin t4 = 8'(((m2[1] | t3) ^ {m2[0][3:0],m2[0][7:4]})); m1[3][2] <= 1'({m1[2][3:0],m1[2][7:4]}); m2[2][7:4] <= 4'(m2[1]); end t4 = 8'(m1[3]); t3 = 8'(t3); end m2[2] <= 8'((m2[2] + (m1[1] | m1[3]))); if (a[5]) begin t3 = m1[2]; for (int i5=0;i5<3;i5++) begin m1[2][2] <= 1'(m1[2]); t4[2] = 1'({m2[1][3:0],m2[1][7:4]}); end m1[0] <= 8'(8'hf4); end t3[2] = 1'(((a + m1[2]) & m1[2])); m1[0] <= t4; end
always_ff @(posedge clk) begin logic [7:0] t8, t9; t8 = m2[0]; t9 = m6[0]; m6[1] <= {m2[1][3:0],m2[1][7:4]}; m6[1] <= 8'((m7[2] + (a - m7[2]))); if (s) begin for (int i10=0;i10<cnt;i10++) begin t8 = 8'(((m2[2] - t8) + {m7[0][3:0],m7[0][7:4]})); m6[1][2] <= 1'({m2[1][3:0],m2[1][7:4]}); m7[1] <= 8'(((m1[1] ^ m7[0]) | m7[2])); end end else begin if (b[6]) begin m7[2] <= 8'(((a[0] ? m6[0] : m7[0]) | (8'hb1 - t9))); m7[0][2] <= 1'(((m7[0] - t8) | m7[2])); m7[1] <= 8'(((b ^ t9) - (m1[1] | m6[0]))); end m7[0] <= ({m2[0][3:0],m2[0][7:4]} ^ t9); t9 = 8'(a); end m7[1][3:0] <= 4'(m6[2]); m7[1] <= t8; end
always_ff @(posedge clk) if (s) m11 <= '{default:0}; else begin logic [7:0] t13, t14; t13 = ((m12[0] - m7[0]) & (m12[1] & 8'h7b)); t14 = m1[3]; m11[3] <= 8'(m1[3]); t14 = 8'(((m2[2] + m1[2]) ^ (a[0] ? m2[2] : m1[3]))); if (a[0]) begin if (b[3]) begin t13 = 8'(m6[0]); t14[7:4] = 4'(((m1[0][5] ? m12[2] : t13) + (a[0] ? m1[1] : m11[3]))); t14 = 8'(((a[0] ? a : t14) | m11[3])); end else begin t14 = 8'({m2[0][3:0],m2[0][7:4]}); t14[3:0] = 4'((s ? m7[1] : (b - m11[0]))); end t13[7:4] = 4'(((t13 | m2[2]) - (m7[0] | m11[0]))); end if ((m1[3] > 8'h4f)) begin m11[1][3:0] <= 4'({m2[2][3:0],m2[2][7:4]}); end if (s) begin t14 = m1[1]; end m11[3] <= t14; end
always_ff @(posedge clk) if (s) m15[0][3:0] <= 4'(((m6[2] ^ m6[1]) & m1[0])); else m15[0][7:4] <= 4'(((m6[2] | m2[1]) ^ m2[2]));
always_ff @(posedge clk) if (s) m15[1][3:0] <= 4'(((m12[2] ^ m6[2]) + {m7[1][3:0],m7[1][7:4]})); else m15[1][7:4] <= 4'(a);
always_ff @(posedge clk) m15[2] <= (((m7[2] > 8'hd5) ? b : m7[2]) + m6[0]);
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
assign o7 = m6[0];
assign o8 = m6[1];
assign o9 = m6[2];
assign o10 = m7[0];
assign o11 = m7[1];
assign o12 = m7[2];
assign o13 = m11[0];
assign o14 = m11[1];
assign o15 = m11[2];
assign o16 = m11[3];
assign o17 = m12[0];
assign o18 = m12[1];
assign o19 = m12[2];
assign o20 = m15[0];
assign o21 = m15[1];
assign o22 = m15[2];
endmodule

//C clk=2@0
module c736000046(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [2];
logic [7:0] m2 [4];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[3] : f3(n-2'd1, x + m1[1]); endfunction
logic [7:0] m6 [4];
logic [7:0] m7 [4];
always_ff @(posedge clk) if (s) m2 <= '{default:0}; else begin logic [7:0] t4, t5; t4 = a; t5 = (m1[1] + (b - m2[0])); if ((m2[2] > 8'hb8)) begin if (a[0]) begin m2[2] <= 8'(m2[1]); end else begin m1[0][7:4] <= 4'((s ? m2[3] : (t5 - m1[1]))); end end m2[1] <= 8'(m1[1]); m1[0][7:4] <= 4'({m2[2][3:0],m2[2][7:4]}); m2[2] <= t5; end
always_latch begin if (s) m6[0] = m1[0]; if (a[0]) m6[1] = ({m1[0][3:0],m1[0][7:4]} - ((m2[0] > 8'h47) ? m2[1] : b)); if (a[0]) m6[2] = (b ^ m2[0]); if (s) m6[3] = b; end
always_comb begin m7[0] = m2[1]; m7[1] = (m6[2] & (m2[0] & m6[2])); m7[2] = ((m6[3] + m6[3]) & (8'hbc ^ 8'hd4)); m7[3] = (m1[1] | (b & m2[1])); m7[0] = ((m6[1] > 8'hb4) ? m7[2] : (s ? b : m1[1])); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
assign o6 = m6[0];
assign o7 = m6[1];
assign o8 = m6[2];
assign o9 = m6[3];
assign o10 = m7[0];
assign o11 = m7[1];
assign o12 = m7[2];
assign o13 = m7[3];
endmodule

//C clk=2@0
module c736000047(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9);
logic [7:0] m1 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m3_t; m3_t m3 [2];
logic [7:0] m4 [3];
always_ff @(posedge clk) m1[0] <= b;
always_ff @(posedge clk) m1[1] <= ((b - b) ^ (a + a));
always_ff @(posedge clk) m1[2] <= (b[3] ? b : (8'h1e & b));
always_latch begin if (b[1]) m2[0] = a; if (b[1]) m2[1] = m1[0]; end
always_comb begin m3[0] = (m2[0] & (m2[0] + b)); m3[1] = ((a - m1[1]) & a); m3[0] = 8'(((m3[1] & m2[0]) ^ (m1[1] + m1[0]))); end
always_comb begin m4[0] = m3[0]; m4[1] = {b[3:0],b[7:4]}; m4[2] = ((m2[0] ^ m1[2]) + (m3[1] + m3[1])); m4[2][3:0] = 4'((m3[0][6] ? (m4[1] - m3[0]) : m2[0])); m4[2] = 8'(((m4[1] & m4[1]) - m4[1])); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m3[0];
assign o6 = m3[1];
assign o7 = m4[0];
assign o8 = m4[1];
assign o9 = m4[2];
endmodule

//C clk=2@0
module c736000049(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
logic [7:0] m1 [3];
logic [7:0] m2 [3];
logic [7:0] m6 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m7_t; m7_t m7 [2];
always_comb begin m1[0] = a; m1[1] = (8'h31 + (8'h78 | a)); m1[2] = (8'hb4 + 8'hb8); m1[1][2] = 1'(((m1[2] & b) & m1[1])); m1[2] = 8'({a[3:0],a[7:4]}); end
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = ((b + 8'h85) ^ (m1[1] & m2[0])); t4 = (s ? (m1[0] + b) : 8'h48); m2[0][7:4] <= 4'(((a[0] ? m2[1] : m2[0]) - t3)); /*verilator unroll_disable*/ for (int i5=0;i5<3;i5++) begin m2[2] <= 8'((m2[2] ^ a)); end m2[2] <= t3; end
always_ff @(posedge clk) m6[0] <= ((8'h5d & m1[1]) & (m1[2] + m2[1]));
always_ff @(posedge clk) m6[1] <= b;
always_ff @(posedge clk) m6[2] <= m2[0];
always_ff @(posedge clk) m6[3] <= (m1[2] - (m2[2] | a));
always_ff @(posedge clk) if (s) m7 <= '{default:0}; else begin logic [7:0] t8, t9; t8 = ({a[3:0],a[7:4]} ^ (m7[0] + m2[2])); t9 = {m6[0][3:0],m6[0][7:4]}; m7[1] <= 8'((m7[0] - (t9 + m2[1]))); for (int i10=0;i10<3;i10++) begin m7[1][7:4] <= 4'({m6[1][3:0],m6[1][7:4]}); t8[7:4] = 4'((m7[1] ^ m6[1])); end m7[0][3:0] <= 4'({m6[3][3:0],m6[3][7:4]}); m7[1] <= t9; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m2[2];
assign o6 = m6[0];
assign o7 = m6[1];
assign o8 = m6[2];
assign o9 = m6[3];
assign o10 = m7[0];
assign o11 = m7[1];
endmodule

//C clk=2@0
module c736000052(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5);
logic [7:0] m1 [2];
logic [7:0] m2 [4];
always_comb begin m1[0] = ((8'h03 & b) & (a - 8'h4e)); m1[1] = (b + 8'h38); m1[1] = ((b | m1[0]) | m1[0]); end
always_latch begin if (a[0]) m2[0] = 8'haa; if (a[0]) m2[1] = ((m1[1] & 8'h32) + (a + a)); if (a[0]) m2[2] = a; if (s) m2[3] = ((m1[1] ^ 8'h6e) + (m1[1] | m1[0])); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
endmodule

//C clk=2@0
module c736000053(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [2];
logic [7:0] m2 [3];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[2] : f3(n-2'd1, x + m2[0]); endfunction
typedef struct packed {logic [2:0] h; logic [4:0] l;} m7_t; m7_t m7 [3];
logic [7:0] m8 [4];
always_ff @(posedge clk) if (s) m1[0][3:0] <= 4'({a[3:0],a[7:4]}); else m1[0][7:4] <= 4'((a & (8'hb5 + b)));
always_ff @(posedge clk) if (a[0]) m1[1][3:0] <= 4'((8'ha8 ^ (b + 8'h90))); else m1[1][7:4] <= 4'((((b > 8'h80) ? 8'he9 : b) | {a[3:0],a[7:4]}));
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = a; t5 = 8'he4; m2[1] <= 8'(m1[1]); m2[2] <= 8'((t5 ^ (a[0] ? 8'h97 : 8'h56))); t5[7:4] = 4'({a[3:0],a[7:4]}); for (int i6=0;i6<cnt;i6++) begin m2[0] <= 8'({m2[2][3:0],m2[2][7:4]}); m2[1][3:0] <= 4'({m2[2][3:0],m2[2][7:4]}); m2[0][2] <= 1'(t4); end m2[0] <= t5; end
always_ff @(posedge clk) if (s) m8 <= '{default:0}; else begin logic [7:0] t9, t10; t9 = (m2[1] + (m8[1] & m8[0])); t10 = b; m7[0] <= 8'((a[0] ? (m2[0] ^ b) : m2[0])); m8[2] <= 8'((m7[1] & m8[3])); m7[0] <= t9; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m7[0];
assign o6 = m7[1];
assign o7 = m7[2];
assign o8 = m8[0];
assign o9 = m8[1];
assign o10 = m8[2];
assign o11 = m8[3];
endmodule

//C clk=2@0
module c736000054(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10);
logic [7:0] m1 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [2];
logic [7:0] m6 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m7_t; m7_t m7 [2];
always_comb begin m1[0] = (a | (a[0] ? 8'h31 : 8'hd2)); m1[1] = ((8'hbd - b) & (b[3] ? 8'h2d : a)); m1[2] = (a ^ {a[3:0],a[7:4]}); m1[0][2] = 1'((a ^ m1[2])); if (s) begin if (s) begin m1[0] = 8'(m1[1]); end else begin m1[0] = 8'({a[3:0],a[7:4]}); m1[1][3:0] = 4'(m1[2]); m1[2][3:0] = 4'((b | (8'hc5 + m1[2]))); end end else begin m1[2][3:0] = 4'(((m1[2] | m1[0]) + (m1[1] & m1[2]))); m1[1][2] = 1'((m1[0] & (a - b))); end m1[0][3:0] = 4'(m1[2]); end
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = m2[0]; t4 = ((b[3] ? b : b) - (b - m1[2])); m2[0][3:0] <= 4'(((m1[2] & t3) - (a + m2[1]))); for (int i5=0;i5<3;i5++) begin m2[0][7:4] <= 4'(((m1[1] ^ m2[1]) - t4)); m2[1] <= 8'(((t4 ^ 8'hda) - t4)); end t4[7:4] = 4'(((m2[1] - m1[1]) + t3)); m2[1][2] <= 1'(m2[1]); m2[1] <= t3; end
always_ff @(posedge clk) if (a[0]) m6[0][3:0] <= 4'((s ? (m1[0] + a) : (m1[0] - m1[2]))); else m6[0][7:4] <= 4'((b & b));
always_ff @(posedge clk) if (b[3]) m6[1][3:0] <= 4'(((b > 8'h3a) ? (b[3] ? m2[0] : m1[0]) : 8'hf8)); else m6[1][7:4] <= 4'(((m1[2] - m2[0]) & (m1[2] - b)));
always_ff @(posedge clk) if (b[2]) m6[2][3:0] <= 4'(m1[1]); else m6[2][7:4] <= 4'(((m1[0] & m1[0]) ^ (m2[0] ^ m2[1])));
always_ff @(posedge clk) m6[3] <= (b ^ (m2[1] + m1[1]));
always_comb begin m7[0] = ((m2[1] - m6[1]) | (8'h01 - b)); m7[1] = b; m7[0] = m6[0]; m7[1][3:0] = 4'(m1[1]); m7[0] = 8'(m7[1]); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m6[0];
assign o6 = m6[1];
assign o7 = m6[2];
assign o8 = m6[3];
assign o9 = m7[0];
assign o10 = m7[1];
endmodule

//C clk=2@0
module c736000056(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14);
logic [7:0] m1 [4];
logic [7:0] m2 [4];
logic [7:0] m3 [3];
logic [7:0] m4 [4];
function automatic logic [7:0] f5(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m4[2] : f5(n-2'd1, x + m3[0]); endfunction
always_comb begin m1[0] = ((b | b) & (b[3] ? a : a)); m1[1] = (((a > 8'h14) ? 8'hfa : a) - {a[3:0],a[7:4]}); m1[2] = (8'h26 | 8'ha9); m1[3] = (b + 8'h70); if (b[5]) begin m1[2][7:4] = 4'(((m1[3] & m1[2]) - m1[1])); if (m1[3][3]) begin m1[1] = 8'({m1[0][3:0],m1[0][7:4]}); m1[2] = 8'(((m1[0] & m1[3]) & (m1[1] | m1[1]))); m1[2] = 8'(a); end else begin m1[2] = 8'({a[3:0],a[7:4]}); m1[2][2] = 1'(((b - m1[3]) | (m1[3] - m1[2]))); end end m1[1] = 8'(8'h5d); m1[2] = 8'(8'h66); end
always_ff @(posedge clk) m2[0] <= ((b - m1[0]) - 8'h59);
always_ff @(posedge clk) m2[1] <= ((m1[2] & m1[1]) & ((a > 8'hf7) ? 8'h48 : m1[1]));
always_ff @(posedge clk) if (s) m2[2][3:0] <= 4'(((b ^ 8'h4f) - m1[0])); else m2[2][7:4] <= 4'((b[2] ? ((m1[3] > 8'hef) ? b : m1[2]) : (8'h7c + m1[1])));
always_ff @(posedge clk) m2[3] <= m1[1];
always_ff @(posedge clk) begin logic [7:0] t6, t7; t6 = (m4[0] - m1[0]); t7 = ((s ? m4[3] : m2[0]) - (m1[1] | m4[0])); m4[1][3:0] <= 4'((m4[1] | (8'he4 ^ m3[1]))); if (s) begin if ((a > 8'hb1)) begin t7 = 8'(((b & t6) - (t7 + m2[3]))); end else begin m4[0] <= 8'(m2[3]); m4[1] <= 8'(((a - m1[1]) ^ m1[1])); end t7[2] = 1'(8'h41); m4[0][3:0] <= 4'(m2[3]); end m4[1] <= t6; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
assign o7 = m2[3];
assign o8 = m3[0];
assign o9 = m3[1];
assign o10 = m3[2];
assign o11 = m4[0];
assign o12 = m4[1];
assign o13 = m4[2];
assign o14 = m4[3];
endmodule

//C clk=2@0
module c736000057(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [4];
logic [7:0] m2 [2];
logic [7:0] m6 [3];
always_ff @(posedge clk) if (s) m2 <= '{default:0}; else begin logic [7:0] t3, t4; t3 = (m1[1] | (m1[0] & m1[3])); t4 = (m2[1] - (m2[1] & m1[2])); for (int i5=0;i5<3;i5++) begin m1[3][7:4] <= 4'(m2[1]); m1[2][7:4] <= 4'((b[3] ? (m1[1] | m1[3]) : (m1[1] + m2[1]))); t4[2] = 1'((m1[2] & {t4[3:0],t4[7:4]})); end t3 = 8'(t3); t4 = 8'(((b[3] ? b : m2[0]) - t3)); t3 = 8'((m1[3] ^ m1[0])); m1[0] <= 8'(({m2[0][3:0],m2[0][7:4]} + t4)); m1[0] <= t3; end
always_ff @(posedge clk) if (b[3]) m6[0][3:0] <= 4'((m1[2][4] ? (m1[0] ^ b) : {m1[2][3:0],m1[2][7:4]})); else m6[0][7:4] <= 4'((m1[1] + (8'h8c - m1[1])));
always_ff @(posedge clk) m6[1] <= ((m2[1] | m1[2]) & (b ^ m2[1]));
always_ff @(posedge clk) if (s) m6[2][3:0] <= 4'((b[3] ? (8'h10 ^ m1[0]) : m1[1])); else m6[2][7:4] <= 4'((m1[3] ^ (b & m1[3])));
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m6[0];
assign o7 = m6[1];
assign o8 = m6[2];
endmodule

//C clk=2@0
module c736000058(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m3_t; m3_t m3 [2];
function automatic logic [7:0] f4(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[0] : f4(n-2'd1, x + m2[2]); endfunction
logic [7:0] m9 [3];
always_latch begin if (s) m1[0] = (s ? a : (a | 8'h79)); if (a[0]) m1[1] = ((s ? b : 8'h63) | 8'hb9); if (s) m1[2] = {a[3:0],a[7:4]}; if (a[0]) m1[3] = 8'h98; end
always_ff @(posedge clk) if (s) m3 <= '{default:0}; else begin logic [7:0] t5, t6; t5 = (m3[1] + (a + m2[2])); t6 = ((m3[0] - m2[1]) | m3[0]); /*verilator unroll_disable*/ for (int i7=0;i7<3;i7++) begin m3[0] <= 8'(m3[0]); t6[3:0] = 4'((m1[3] | m3[0])); m2[0][7:4] <= 4'((b[3] ? (t5 + 8'haa) : (b & b))); end t5[2] = 1'(((m2[0] | m3[0]) & m3[1])); for (int i8=0;i8<cnt;i8++) begin m3[0] <= 8'((s ? b : m1[1])); end m2[0] <= t5; end
always_ff @(posedge clk) if (b[3]) m9[0][3:0] <= 4'(b); else m9[0][7:4] <= 4'(m2[1]);
always_ff @(posedge clk) m9[1] <= ({m3[1][3:0],m3[1][7:4]} + m2[1]);
always_ff @(posedge clk) if ((m1[0] > 8'h84)) m9[2][3:0] <= 4'(m1[3]); else m9[2][7:4] <= 4'(m1[0]);
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
assign o7 = m3[0];
assign o8 = m3[1];
assign o9 = m9[0];
assign o10 = m9[1];
assign o11 = m9[2];
endmodule

//C clk=2@0
module c736000059(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m4_t; m4_t m4 [2];
always_ff @(posedge clk) begin logic [7:0] t2, t3; t2 = m1[2]; t3 = (m1[1] + m1[0]); m1[1] <= 8'(((m1[0][3] ? t3 : t3) - {t2[3:0],t2[7:4]})); if (m1[2][3]) begin m1[0][7:4] <= 4'(8'h79); end else begin if (b[3]) begin m1[1][3:0] <= 4'(((t3[3] ? t2 : t3) - (m1[2] - m1[0]))); m1[0] <= 8'(((a - t3) - (a[0] ? t3 : m1[0]))); m1[2] <= 8'(t2); end t2 = 8'(b); end if (a[6]) begin t2 = 8'((b ^ (b[5] ? m1[1] : b))); m1[2][3:0] <= 4'((8'h7b & 8'hfa)); end m1[1] <= t2; end
always_latch begin if (s) m4[0] = ((m1[0] ^ a) | b); if (b[1]) m4[1] = 8'h20; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m4[0];
assign o4 = m4[1];
endmodule

//C clk=2@0
module c736000060(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
logic [7:0] m1 [2];
logic [7:0] m2 [4];
logic [7:0] m5 [2];
logic [7:0] m6 [2];
logic [7:0] m7 [2];
always_ff @(posedge clk) begin logic [7:0] t3, t4; t3 = (m2[2] & m2[3]); t4 = ({m2[2][3:0],m2[2][7:4]} ^ b); m2[2] <= 8'(((b[3] ? m2[2] : 8'h61) ^ (b + 8'he0))); t3 = 8'(m2[2]); m2[2] <= ((a > 8'hcf) ? m2[1] : m2[0]); if (b[3]) begin m2[2] <= 8'((m2[0] - (s ? m1[0] : t4))); m1[1][7:4] <= 4'(m1[1]); end m2[1] <= t3; end
always_comb begin m5[0] = a; m5[1] = (m1[1][4] ? {m2[2][3:0],m2[2][7:4]} : (m2[0][2] ? m1[0] : a)); m5[0][2] = 1'(m1[0]); m5[1] = (8'hc6 - {m5[0][3:0],m5[0][7:4]}); end
always_ff @(posedge clk) if ((a > 8'hb0)) m6[0][3:0] <= 4'({m2[1][3:0],m2[1][7:4]}); else m6[0][7:4] <= 4'(8'h46);
always_ff @(posedge clk) m6[1] <= b;
always_latch begin if (s) m7[0] = ((a[0] ? m2[0] : 8'h0a) ^ (m6[0] | m2[2])); if (a[0]) m7[1] = m1[1]; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
assign o6 = m5[0];
assign o7 = m5[1];
assign o8 = m6[0];
assign o9 = m6[1];
assign o10 = m7[0];
assign o11 = m7[1];
endmodule

//C clk=2@0
module c736000061(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[1] : f3(n-2'd1, x + m2[2]); endfunction
always_comb begin m1[0] = ((b[1] ? b : 8'hc5) & (a - a)); m1[1] = ({a[3:0],a[7:4]} | (8'h32 - 8'hc3)); m1[0][3:0] = 4'(m1[1]); m1[1][3:0] = 4'((s ? (b - m1[1]) : 8'ha3)); end
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = 8'h8f; t5 = (m2[0] | 8'hab); m2[1] = 8'(((m2[2] ^ m2[2]) | (a + m2[0]))); m2[0][2] = 1'(m2[0]); if (b[3]) begin t5[2] = 1'(((m2[1] & m2[1]) | (s ? m1[1] : m2[1]))); end m2[1] = t5; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
endmodule

//C clk=2@0
module c736000062(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6);
logic [7:0] m1 [3];
logic [7:0] m2 [4];
always_ff @(posedge clk) m1[0] <= (b[6] ? (a - b) : (8'hfd | a));
always_ff @(posedge clk) if (s) m1[1][3:0] <= 4'(((8'h22 - b) ^ (b | a))); else m1[1][7:4] <= 4'(a);
always_ff @(posedge clk) if (b[3]) m1[2][3:0] <= 4'(((b | b) + (b[3] ? b : a))); else m1[2][7:4] <= 4'((a[0] ? (a ^ b) : a));
always_ff @(posedge clk) if (a[0]) m2[0][3:0] <= 4'(a); else m2[0][7:4] <= 4'((a + (8'h26 + m1[1])));
always_ff @(posedge clk) m2[1] <= b;
always_ff @(posedge clk) if (a[0]) m2[2][3:0] <= 4'(((m1[2] - m1[1]) - {m1[0][3:0],m1[0][7:4]})); else m2[2][7:4] <= 4'(m1[1]);
always_ff @(posedge clk) m2[3] <= m1[0];
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m2[2];
assign o6 = m2[3];
endmodule

//C clk=2@0
module c736000065(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5);
logic [7:0] m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [2];
always_latch begin if (s) m1[0] = 8'h50; if (a[0]) m1[1] = 8'hd7; if (s) m1[2] = ((a & a) ^ (b & a)); if (b[1]) m1[3] = 8'h3c; end
always_ff @(posedge clk) if (s) m2 <= '{default:0}; else begin logic [7:0] t3, t4; t3 = (s ? (m1[1] - 8'h6b) : (b | m1[2])); t4 = {m2[0][3:0],m2[0][7:4]}; t4[2] = 1'({m1[1][3:0],m1[1][7:4]}); t3[7:4] = 4'(m2[0]); for (int i5=0;i5<3;i5++) begin t3[3:0] = 4'(m1[0]); end m2[1] <= t4; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
endmodule

//C clk=2@0
module c736000066(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12, output logic [7:0] o13, output logic [7:0] o14, output logic [7:0] o15, output logic [7:0] o16, output logic [7:0] o17);
logic [7:0] m1 [3];
logic [7:0] m2 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m3_t; m3_t m3 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m4_t; m4_t m4 [3];
logic [7:0] m5 [4];
function automatic logic [7:0] f6(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m5[1] : f6(n-2'd1, x + m5[1]); endfunction
always_comb begin m1[0] = ((b[1] ? 8'hbe : a) + (8'h96 ^ 8'h01)); m1[1] = a; m1[2] = a; m1[1] = (m1[1] + (m1[0] - m1[0])); end
always_comb begin m2[0] = m1[1]; m2[1] = (m1[1] | (m1[1] | b)); m2[2] = (m1[2] & (m1[0] + m1[2])); m2[3] = (m1[0] ^ 8'h52); if ((b > 8'h09)) begin m2[3] = 8'((a[0] ? m2[0] : a)); end end
always_latch begin if (a[0]) m3[0] = ((s ? m1[2] : m1[1]) | a); if (a[0]) m3[1] = m1[2]; if (b[1]) m3[2] = (8'hd0 | (m2[2] | m2[2])); if (s) m3[3] = a; end
always_ff @(posedge clk) begin logic [7:0] t7, t8; t7 = m5[3]; t8 = (m3[1] | {m3[2][3:0],m3[2][7:4]}); for (int i9=0;i9<cnt;i9++) begin m4[1][2] = 1'(m4[2]); m5[2] = 8'(m4[0]); t7 = 8'((m5[2] | (t7 | m5[2]))); end if ((m5[0] > 8'hbb)) begin t8 = 8'(((s ? m4[2] : t7) - (m4[1] | t8))); t8 = 8'(m4[2]); m4[2] = 8'({t8[3:0],t8[7:4]}); end else begin for (int i10=0;i10<3;i10++) begin m4[0] = 8'((m2[0] | (m5[0] - t7))); end m5[2] = 8'(m2[1]); end for (int i11=0;i11<3;i11++) begin m5[3][7:4] = 4'(((b[3] ? m5[2] : m5[2]) + {m5[1][3:0],m5[1][7:4]})); t8 = 8'(((m4[1] - t7) & (m4[1] + m4[0]))); end m4[0][7:4] = 4'(((t7 | m1[1]) + {m3[0][3:0],m3[0][7:4]})); m5[1] = t7; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
assign o5 = m2[2];
assign o6 = m2[3];
assign o7 = m3[0];
assign o8 = m3[1];
assign o9 = m3[2];
assign o10 = m3[3];
assign o11 = m4[0];
assign o12 = m4[1];
assign o13 = m4[2];
assign o14 = m5[0];
assign o15 = m5[1];
assign o16 = m5[2];
assign o17 = m5[3];
endmodule

//C clk=2@0
module c736000067(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9);
logic [7:0] m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [4];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[2] : f3(n-2'd1, x + m1[2]); endfunction
logic [7:0] m7 [2];
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = ((a[0] ? m2[0] : m2[1]) & m1[1]); t5 = (m1[2] + m1[2]); t4[2] = 1'(((m1[3] & 8'h98) ^ (m1[2] + m1[2]))); for (int i6=0;i6<3;i6++) begin m2[1] <= 8'(m1[0]); m1[2] <= 8'(((b[3] ? 8'h29 : m2[0]) | 8'h5b)); end m1[3] <= t5; end
always_comb begin m7[0] = m1[3]; m7[1] = ({m1[2][3:0],m1[2][7:4]} & (m2[2] ^ m2[1])); if ((b > 8'h5a)) begin m7[1] = 8'((b[6] ? (m7[0] | 8'h4c) : (m1[0] & m1[0]))); end m7[0] = 8'({m1[3][3:0],m1[3][7:4]}); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
assign o7 = m2[3];
assign o8 = m7[0];
assign o9 = m7[1];
endmodule

//C clk=2@0
module c736000068(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12);
logic [7:0] m1 [4];
logic [7:0] m4 [3];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m5_t; m5_t m5 [3];
logic [7:0] m6 [3];
always_ff @(posedge clk) begin logic [7:0] t2, t3; t2 = m1[2]; t3 = m1[3]; m1[2][7:4] <= 4'((b[3] ? b : {b[3:0],b[7:4]})); m1[3][2] <= 1'(8'h49); m1[0] <= 8'(m1[0]); t2[2] = 1'({m1[2][3:0],m1[2][7:4]}); t2 = 8'(((8'h19 + m1[3]) + (a[0] ? a : 8'h34))); t3[2] = 1'({m1[2][3:0],m1[2][7:4]}); m1[2] <= t2; end
always_comb begin m4[0] = ({m1[3][3:0],m1[3][7:4]} & m1[2]); m4[1] = m1[0]; m4[2] = (m1[0] | (a & 8'h11)); m4[2][3:0] = 4'((m4[0] - (m1[1] + m1[1]))); m4[0][3:0] = 4'(m4[0]); m4[2][3:0] = 4'((a + m4[1])); end
always_ff @(posedge clk) if (s) m6 <= '{default:0}; else begin logic [7:0] t7, t8; t7 = 8'hd1; t8 = m5[0]; m5[2] <= 8'({m5[1][3:0],m5[1][7:4]}); if (s) begin for (int i9=0;i9<3;i9++) begin m6[1] <= 8'(((m1[3] & a) ^ (m4[0] + b))); t7[7:4] = 4'((8'h1a | (m5[1] | m5[1]))); t7 = 8'(m5[0]); end end m6[0][7:4] <= 4'(m6[1]); m6[0] <= 8'(m4[1]); m5[0] <= t7; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m4[0];
assign o5 = m4[1];
assign o6 = m4[2];
assign o7 = m5[0];
assign o8 = m5[1];
assign o9 = m5[2];
assign o10 = m6[0];
assign o11 = m6[1];
assign o12 = m6[2];
endmodule

module t(input  clk, input  s_, input [7:0] a__7_0_, input [7:0] b__7_0_, input [1:0] cnt__1_0_, output [7:0] o0_o0, output [7:0] o0_o1, output [7:0] o0_o2, output [7:0] o0_o3, output [7:0] o0_o4, output [7:0] o1_o0, output [7:0] o1_o1, output [7:0] o1_o2, output [7:0] o1_o3, output [7:0] o1_o4, output [7:0] o1_o5, output [7:0] o1_o6, output [7:0] o1_o7, output [7:0] o1_o8, output [7:0] o1_o9, output [7:0] o2_o0, output [7:0] o2_o1, output [7:0] o2_o2, output [7:0] o2_o3, output [7:0] o2_o4, output [7:0] o2_o5, output [7:0] o2_o6, output [7:0] o2_o7, output [7:0] o2_o8, output [7:0] o2_o9, output [7:0] o2_o10, output [7:0] o2_o11, output [7:0] o2_o12, output [7:0] o2_o13, output [7:0] o3_o0, output [7:0] o3_o1, output [7:0] o3_o2, output [7:0] o3_o3, output [7:0] o3_o4, output [7:0] o3_o5, output [7:0] o3_o6, output [7:0] o3_o7, output [7:0] o3_o8, output [7:0] o3_o9, output [7:0] o3_o10, output [7:0] o3_o11, output [7:0] o3_o12, output [7:0] o3_o13, output [7:0] o4_o0, output [7:0] o4_o1, output [7:0] o4_o2, output [7:0] o4_o3, output [7:0] o4_o4, output [7:0] o4_o5, output [7:0] o4_o6, output [7:0] o4_o7, output [7:0] o4_o8, output [7:0] o4_o9, output [7:0] o4_o10, output [7:0] o4_o11, output [7:0] o4_o12, output [7:0] o4_o13, output [7:0] o4_o14, output [7:0] o4_o15, output [7:0] o5_o0, output [7:0] o5_o1, output [7:0] o5_o2, output [7:0] o5_o3, output [7:0] o5_o4, output [7:0] o5_o5, output [7:0] o5_o6, output [7:0] o5_o7, output [7:0] o5_o8, output [7:0] o5_o9, output [7:0] o5_o10, output [7:0] o5_o11, output [7:0] o6_o0, output [7:0] o6_o1, output [7:0] o6_o2, output [7:0] o6_o3, output [7:0] o6_o4, output [7:0] o7_o0, output [7:0] o7_o1, output [7:0] o7_o2, output [7:0] o7_o3, output [7:0] o7_o4, output [7:0] o7_o5, output [7:0] o7_o6, output [7:0] o7_o7, output [7:0] o7_o8, output [7:0] o8_o0, output [7:0] o8_o1, output [7:0] o8_o2, output [7:0] o8_o3, output [7:0] o8_o4, output [7:0] o8_o5, output [7:0] o8_o6, output [7:0] o8_o7, output [7:0] o8_o8, output [7:0] o9_o0, output [7:0] o9_o1, output [7:0] o9_o2, output [7:0] o9_o3, output [7:0] o9_o4, output [7:0] o9_o5, output [7:0] o9_o6, output [7:0] o9_o7, output [7:0] o9_o8, output [7:0] o10_o0, output [7:0] o10_o1, output [7:0] o10_o2, output [7:0] o10_o3, output [7:0] o10_o4, output [7:0] o10_o5, output [7:0] o10_o6, output [7:0] o10_o7, output [7:0] o11_o0, output [7:0] o11_o1, output [7:0] o11_o2, output [7:0] o11_o3, output [7:0] o11_o4, output [7:0] o11_o5, output [7:0] o12_o0, output [7:0] o12_o1, output [7:0] o12_o2, output [7:0] o12_o3, output [7:0] o12_o4, output [7:0] o13_o0, output [7:0] o13_o1, output [7:0] o13_o2, output [7:0] o13_o3, output [7:0] o13_o4, output [7:0] o13_o5, output [7:0] o13_o6, output [7:0] o13_o7, output [7:0] o13_o8, output [7:0] o13_o9, output [7:0] o13_o10, output [7:0] o13_o11, output [7:0] o13_o12, output [7:0] o13_o13, output [7:0] o13_o14, output [7:0] o13_o15, output [7:0] o13_o16, output [7:0] o13_o17, output [7:0] o14_o0, output [7:0] o14_o1, output [7:0] o14_o2, output [7:0] o14_o3, output [7:0] o14_o4, output [7:0] o14_o5, output [7:0] o14_o6, output [7:0] o14_o7, output [7:0] o14_o8, output [7:0] o14_o9, output [7:0] o14_o10, output [7:0] o14_o11, output [7:0] o14_o12, output [7:0] o14_o13, output [7:0] o14_o14, output [7:0] o14_o15, output [7:0] o15_o0, output [7:0] o15_o1, output [7:0] o15_o2, output [7:0] o15_o3, output [7:0] o15_o4, output [7:0] o16_o0, output [7:0] o16_o1, output [7:0] o16_o2, output [7:0] o16_o3, output [7:0] o16_o4, output [7:0] o16_o5, output [7:0] o17_o0, output [7:0] o17_o1, output [7:0] o17_o2, output [7:0] o17_o3, output [7:0] o17_o4, output [7:0] o17_o5, output [7:0] o18_o0, output [7:0] o18_o1, output [7:0] o18_o2, output [7:0] o18_o3, output [7:0] o18_o4, output [7:0] o18_o5, output [7:0] o18_o6, output [7:0] o18_o7, output [7:0] o18_o8, output [7:0] o19_o0, output [7:0] o19_o1, output [7:0] o19_o2, output [7:0] o19_o3, output [7:0] o19_o4, output [7:0] o19_o5, output [7:0] o19_o6, output [7:0] o19_o7, output [7:0] o19_o8, output [7:0] o19_o9, output [7:0] o19_o10, output [7:0] o19_o11, output [7:0] o20_o0, output [7:0] o20_o1, output [7:0] o20_o2, output [7:0] o20_o3, output [7:0] o20_o4, output [7:0] o20_o5, output [7:0] o20_o6, output [7:0] o20_o7, output [7:0] o20_o8, output [7:0] o20_o9, output [7:0] o20_o10, output [7:0] o21_o0, output [7:0] o21_o1, output [7:0] o21_o2, output [7:0] o21_o3, output [7:0] o21_o4, output [7:0] o21_o5, output [7:0] o21_o6, output [7:0] o21_o7, output [7:0] o22_o0, output [7:0] o22_o1, output [7:0] o22_o2, output [7:0] o22_o3, output [7:0] o22_o4, output [7:0] o22_o5, output [7:0] o22_o6, output [7:0] o22_o7, output [7:0] o22_o8, output [7:0] o22_o9, output [7:0] o22_o10, output [7:0] o22_o11, output [7:0] o22_o12, output [7:0] o22_o13, output [7:0] o22_o14, output [7:0] o22_o15, output [7:0] o22_o16, output [7:0] o22_o17, output [7:0] o23_o0, output [7:0] o23_o1, output [7:0] o23_o2, output [7:0] o23_o3, output [7:0] o23_o4, output [7:0] o23_o5, output [7:0] o23_o6, output [7:0] o23_o7, output [7:0] o23_o8, output [7:0] o23_o9, output [7:0] o23_o10, output [7:0] o23_o11, output [7:0] o23_o12, output [7:0] o23_o13, output [7:0] o23_o14, output [7:0] o23_o15, output [7:0] o23_o16, output [7:0] o23_o17, output [7:0] o23_o18, output [7:0] o23_o19, output [7:0] o23_o20, output [7:0] o24_o0, output [7:0] o24_o1, output [7:0] o24_o2, output [7:0] o24_o3, output [7:0] o24_o4, output [7:0] o24_o5, output [7:0] o24_o6, output [7:0] o24_o7, output [7:0] o24_o8, output [7:0] o24_o9, output [7:0] o24_o10, output [7:0] o24_o11, output [7:0] o24_o12, output [7:0] o25_o0, output [7:0] o25_o1, output [7:0] o25_o2, output [7:0] o25_o3, output [7:0] o25_o4, output [7:0] o25_o5, output [7:0] o25_o6, output [7:0] o25_o7, output [7:0] o25_o8, output [7:0] o25_o9, output [7:0] o25_o10, output [7:0] o25_o11, output [7:0] o25_o12, output [7:0] o25_o13, output [7:0] o26_o0, output [7:0] o26_o1, output [7:0] o26_o2, output [7:0] o26_o3, output [7:0] o26_o4, output [7:0] o26_o5, output [7:0] o26_o6, output [7:0] o26_o7, output [7:0] o26_o8, output [7:0] o26_o9, output [7:0] o27_o0, output [7:0] o27_o1, output [7:0] o27_o2, output [7:0] o27_o3, output [7:0] o27_o4, output [7:0] o27_o5, output [7:0] o27_o6, output [7:0] o28_o0, output [7:0] o28_o1, output [7:0] o28_o2, output [7:0] o28_o3, output [7:0] o28_o4, output [7:0] o28_o5, output [7:0] o28_o6, output [7:0] o28_o7, output [7:0] o28_o8, output [7:0] o28_o9, output [7:0] o28_o10, output [7:0] o28_o11, output [7:0] o28_o12, output [7:0] o28_o13, output [7:0] o28_o14, output [7:0] o28_o15, output [7:0] o28_o16, output [7:0] o28_o17, output [7:0] o28_o18, output [7:0] o29_o0, output [7:0] o29_o1, output [7:0] o29_o2, output [7:0] o29_o3, output [7:0] o29_o4, output [7:0] o30_o0, output [7:0] o30_o1, output [7:0] o30_o2, output [7:0] o30_o3, output [7:0] o30_o4, output [7:0] o30_o5, output [7:0] o30_o6, output [7:0] o30_o7, output [7:0] o30_o8, output [7:0] o30_o9, output [7:0] o30_o10, output [7:0] o30_o11, output [7:0] o30_o12, output [7:0] o30_o13, output [7:0] o30_o14, output [7:0] o30_o15, output [7:0] o30_o16, output [7:0] o30_o17, output [7:0] o30_o18, output [7:0] o30_o19, output [7:0] o30_o20, output [7:0] o30_o21, output [7:0] o30_o22, output [7:0] o31_o0, output [7:0] o31_o1, output [7:0] o31_o2, output [7:0] o31_o3, output [7:0] o31_o4, output [7:0] o31_o5, output [7:0] o31_o6, output [7:0] o31_o7, output [7:0] o31_o8, output [7:0] o31_o9, output [7:0] o31_o10, output [7:0] o31_o11, output [7:0] o31_o12, output [7:0] o31_o13, output [7:0] o32_o0, output [7:0] o32_o1, output [7:0] o32_o2, output [7:0] o32_o3, output [7:0] o32_o4, output [7:0] o32_o5, output [7:0] o32_o6, output [7:0] o32_o7, output [7:0] o32_o8, output [7:0] o32_o9, output [7:0] o33_o0, output [7:0] o33_o1, output [7:0] o33_o2, output [7:0] o33_o3, output [7:0] o33_o4, output [7:0] o33_o5, output [7:0] o33_o6, output [7:0] o33_o7, output [7:0] o33_o8, output [7:0] o33_o9, output [7:0] o33_o10, output [7:0] o33_o11, output [7:0] o34_o0, output [7:0] o34_o1, output [7:0] o34_o2, output [7:0] o34_o3, output [7:0] o34_o4, output [7:0] o34_o5, output [7:0] o35_o0, output [7:0] o35_o1, output [7:0] o35_o2, output [7:0] o35_o3, output [7:0] o35_o4, output [7:0] o35_o5, output [7:0] o35_o6, output [7:0] o35_o7, output [7:0] o35_o8, output [7:0] o35_o9, output [7:0] o35_o10, output [7:0] o35_o11, output [7:0] o36_o0, output [7:0] o36_o1, output [7:0] o36_o2, output [7:0] o36_o3, output [7:0] o36_o4, output [7:0] o36_o5, output [7:0] o36_o6, output [7:0] o36_o7, output [7:0] o36_o8, output [7:0] o36_o9, output [7:0] o36_o10, output [7:0] o37_o0, output [7:0] o37_o1, output [7:0] o37_o2, output [7:0] o37_o3, output [7:0] o37_o4, output [7:0] o37_o5, output [7:0] o37_o6, output [7:0] o37_o7, output [7:0] o37_o8, output [7:0] o37_o9, output [7:0] o37_o10, output [7:0] o37_o11, output [7:0] o37_o12, output [7:0] o37_o13, output [7:0] o37_o14, output [7:0] o38_o0, output [7:0] o38_o1, output [7:0] o38_o2, output [7:0] o38_o3, output [7:0] o38_o4, output [7:0] o38_o5, output [7:0] o38_o6, output [7:0] o38_o7, output [7:0] o38_o8, output [7:0] o39_o0, output [7:0] o39_o1, output [7:0] o39_o2, output [7:0] o39_o3, output [7:0] o39_o4, output [7:0] o39_o5, output [7:0] o39_o6, output [7:0] o39_o7, output [7:0] o39_o8, output [7:0] o39_o9, output [7:0] o39_o10, output [7:0] o39_o11, output [7:0] o40_o0, output [7:0] o40_o1, output [7:0] o40_o2, output [7:0] o40_o3, output [7:0] o40_o4, output [7:0] o41_o0, output [7:0] o41_o1, output [7:0] o41_o2, output [7:0] o41_o3, output [7:0] o41_o4, output [7:0] o41_o5, output [7:0] o41_o6, output [7:0] o41_o7, output [7:0] o41_o8, output [7:0] o41_o9, output [7:0] o41_o10, output [7:0] o41_o11, output [7:0] o42_o0, output [7:0] o42_o1, output [7:0] o42_o2, output [7:0] o42_o3, output [7:0] o42_o4, output [7:0] o43_o0, output [7:0] o43_o1, output [7:0] o43_o2, output [7:0] o43_o3, output [7:0] o43_o4, output [7:0] o43_o5, output [7:0] o43_o6, output [7:0] o44_o0, output [7:0] o44_o1, output [7:0] o44_o2, output [7:0] o44_o3, output [7:0] o44_o4, output [7:0] o44_o5, output [7:0] o45_o0, output [7:0] o45_o1, output [7:0] o45_o2, output [7:0] o45_o3, output [7:0] o45_o4, output [7:0] o45_o5, output [7:0] o45_o6, output [7:0] o45_o7, output [7:0] o45_o8, output [7:0] o45_o9, output [7:0] o45_o10, output [7:0] o45_o11, output [7:0] o45_o12, output [7:0] o45_o13, output [7:0] o45_o14, output [7:0] o45_o15, output [7:0] o45_o16, output [7:0] o45_o17, output [7:0] o46_o0, output [7:0] o46_o1, output [7:0] o46_o2, output [7:0] o46_o3, output [7:0] o46_o4, output [7:0] o46_o5, output [7:0] o46_o6, output [7:0] o46_o7, output [7:0] o46_o8, output [7:0] o46_o9, output [7:0] o47_o0, output [7:0] o47_o1, output [7:0] o47_o2, output [7:0] o47_o3, output [7:0] o47_o4, output [7:0] o47_o5, output [7:0] o47_o6, output [7:0] o47_o7, output [7:0] o47_o8, output [7:0] o47_o9, output [7:0] o47_o10, output [7:0] o47_o11, output [7:0] o47_o12);
 c736000000 u0(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o0_o0), .o1(o0_o1), .o2(o0_o2), .o3(o0_o3), .o4(o0_o4));
 c736000001 u1(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o1_o0), .o1(o1_o1), .o2(o1_o2), .o3(o1_o3), .o4(o1_o4), .o5(o1_o5), .o6(o1_o6), .o7(o1_o7), .o8(o1_o8), .o9(o1_o9));
 c736000002 u2(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o2_o0), .o1(o2_o1), .o2(o2_o2), .o3(o2_o3), .o4(o2_o4), .o5(o2_o5), .o6(o2_o6), .o7(o2_o7), .o8(o2_o8), .o9(o2_o9), .o10(o2_o10), .o11(o2_o11), .o12(o2_o12), .o13(o2_o13));
 c736000003 u3(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o3_o0), .o1(o3_o1), .o2(o3_o2), .o3(o3_o3), .o4(o3_o4), .o5(o3_o5), .o6(o3_o6), .o7(o3_o7), .o8(o3_o8), .o9(o3_o9), .o10(o3_o10), .o11(o3_o11), .o12(o3_o12), .o13(o3_o13));
 c736000004 u4(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o4_o0), .o1(o4_o1), .o2(o4_o2), .o3(o4_o3), .o4(o4_o4), .o5(o4_o5), .o6(o4_o6), .o7(o4_o7), .o8(o4_o8), .o9(o4_o9), .o10(o4_o10), .o11(o4_o11), .o12(o4_o12), .o13(o4_o13), .o14(o4_o14), .o15(o4_o15));
 c736000006 u5(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o5_o0), .o1(o5_o1), .o2(o5_o2), .o3(o5_o3), .o4(o5_o4), .o5(o5_o5), .o6(o5_o6), .o7(o5_o7), .o8(o5_o8), .o9(o5_o9), .o10(o5_o10), .o11(o5_o11));
 c736000010 u6(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o6_o0), .o1(o6_o1), .o2(o6_o2), .o3(o6_o3), .o4(o6_o4));
 c736000011 u7(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o7_o0), .o1(o7_o1), .o2(o7_o2), .o3(o7_o3), .o4(o7_o4), .o5(o7_o5), .o6(o7_o6), .o7(o7_o7), .o8(o7_o8));
 c736000012 u8(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o8_o0), .o1(o8_o1), .o2(o8_o2), .o3(o8_o3), .o4(o8_o4), .o5(o8_o5), .o6(o8_o6), .o7(o8_o7), .o8(o8_o8));
 c736000013 u9(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o9_o0), .o1(o9_o1), .o2(o9_o2), .o3(o9_o3), .o4(o9_o4), .o5(o9_o5), .o6(o9_o6), .o7(o9_o7), .o8(o9_o8));
 c736000014 u10(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o10_o0), .o1(o10_o1), .o2(o10_o2), .o3(o10_o3), .o4(o10_o4), .o5(o10_o5), .o6(o10_o6), .o7(o10_o7));
 c736000015 u11(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o11_o0), .o1(o11_o1), .o2(o11_o2), .o3(o11_o3), .o4(o11_o4), .o5(o11_o5));
 c736000017 u12(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o12_o0), .o1(o12_o1), .o2(o12_o2), .o3(o12_o3), .o4(o12_o4));
 c736000020 u13(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o13_o0), .o1(o13_o1), .o2(o13_o2), .o3(o13_o3), .o4(o13_o4), .o5(o13_o5), .o6(o13_o6), .o7(o13_o7), .o8(o13_o8), .o9(o13_o9), .o10(o13_o10), .o11(o13_o11), .o12(o13_o12), .o13(o13_o13), .o14(o13_o14), .o15(o13_o15), .o16(o13_o16), .o17(o13_o17));
 c736000024 u14(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o14_o0), .o1(o14_o1), .o2(o14_o2), .o3(o14_o3), .o4(o14_o4), .o5(o14_o5), .o6(o14_o6), .o7(o14_o7), .o8(o14_o8), .o9(o14_o9), .o10(o14_o10), .o11(o14_o11), .o12(o14_o12), .o13(o14_o13), .o14(o14_o14), .o15(o14_o15));
 c736000025 u15(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o15_o0), .o1(o15_o1), .o2(o15_o2), .o3(o15_o3), .o4(o15_o4));
 c736000026 u16(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o16_o0), .o1(o16_o1), .o2(o16_o2), .o3(o16_o3), .o4(o16_o4), .o5(o16_o5));
 c736000027 u17(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o17_o0), .o1(o17_o1), .o2(o17_o2), .o3(o17_o3), .o4(o17_o4), .o5(o17_o5));
 c736000028 u18(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o18_o0), .o1(o18_o1), .o2(o18_o2), .o3(o18_o3), .o4(o18_o4), .o5(o18_o5), .o6(o18_o6), .o7(o18_o7), .o8(o18_o8));
 c736000029 u19(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o19_o0), .o1(o19_o1), .o2(o19_o2), .o3(o19_o3), .o4(o19_o4), .o5(o19_o5), .o6(o19_o6), .o7(o19_o7), .o8(o19_o8), .o9(o19_o9), .o10(o19_o10), .o11(o19_o11));
 c736000030 u20(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o20_o0), .o1(o20_o1), .o2(o20_o2), .o3(o20_o3), .o4(o20_o4), .o5(o20_o5), .o6(o20_o6), .o7(o20_o7), .o8(o20_o8), .o9(o20_o9), .o10(o20_o10));
 c736000031 u21(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o21_o0), .o1(o21_o1), .o2(o21_o2), .o3(o21_o3), .o4(o21_o4), .o5(o21_o5), .o6(o21_o6), .o7(o21_o7));
 c736000032 u22(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o22_o0), .o1(o22_o1), .o2(o22_o2), .o3(o22_o3), .o4(o22_o4), .o5(o22_o5), .o6(o22_o6), .o7(o22_o7), .o8(o22_o8), .o9(o22_o9), .o10(o22_o10), .o11(o22_o11), .o12(o22_o12), .o13(o22_o13), .o14(o22_o14), .o15(o22_o15), .o16(o22_o16), .o17(o22_o17));
 c736000033 u23(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o23_o0), .o1(o23_o1), .o2(o23_o2), .o3(o23_o3), .o4(o23_o4), .o5(o23_o5), .o6(o23_o6), .o7(o23_o7), .o8(o23_o8), .o9(o23_o9), .o10(o23_o10), .o11(o23_o11), .o12(o23_o12), .o13(o23_o13), .o14(o23_o14), .o15(o23_o15), .o16(o23_o16), .o17(o23_o17), .o18(o23_o18), .o19(o23_o19), .o20(o23_o20));
 c736000039 u24(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o24_o0), .o1(o24_o1), .o2(o24_o2), .o3(o24_o3), .o4(o24_o4), .o5(o24_o5), .o6(o24_o6), .o7(o24_o7), .o8(o24_o8), .o9(o24_o9), .o10(o24_o10), .o11(o24_o11), .o12(o24_o12));
 c736000040 u25(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o25_o0), .o1(o25_o1), .o2(o25_o2), .o3(o25_o3), .o4(o25_o4), .o5(o25_o5), .o6(o25_o6), .o7(o25_o7), .o8(o25_o8), .o9(o25_o9), .o10(o25_o10), .o11(o25_o11), .o12(o25_o12), .o13(o25_o13));
 c736000041 u26(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o26_o0), .o1(o26_o1), .o2(o26_o2), .o3(o26_o3), .o4(o26_o4), .o5(o26_o5), .o6(o26_o6), .o7(o26_o7), .o8(o26_o8), .o9(o26_o9));
 c736000042 u27(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o27_o0), .o1(o27_o1), .o2(o27_o2), .o3(o27_o3), .o4(o27_o4), .o5(o27_o5), .o6(o27_o6));
 c736000043 u28(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o28_o0), .o1(o28_o1), .o2(o28_o2), .o3(o28_o3), .o4(o28_o4), .o5(o28_o5), .o6(o28_o6), .o7(o28_o7), .o8(o28_o8), .o9(o28_o9), .o10(o28_o10), .o11(o28_o11), .o12(o28_o12), .o13(o28_o13), .o14(o28_o14), .o15(o28_o15), .o16(o28_o16), .o17(o28_o17), .o18(o28_o18));
 c736000044 u29(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o29_o0), .o1(o29_o1), .o2(o29_o2), .o3(o29_o3), .o4(o29_o4));
 c736000045 u30(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o30_o0), .o1(o30_o1), .o2(o30_o2), .o3(o30_o3), .o4(o30_o4), .o5(o30_o5), .o6(o30_o6), .o7(o30_o7), .o8(o30_o8), .o9(o30_o9), .o10(o30_o10), .o11(o30_o11), .o12(o30_o12), .o13(o30_o13), .o14(o30_o14), .o15(o30_o15), .o16(o30_o16), .o17(o30_o17), .o18(o30_o18), .o19(o30_o19), .o20(o30_o20), .o21(o30_o21), .o22(o30_o22));
 c736000046 u31(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o31_o0), .o1(o31_o1), .o2(o31_o2), .o3(o31_o3), .o4(o31_o4), .o5(o31_o5), .o6(o31_o6), .o7(o31_o7), .o8(o31_o8), .o9(o31_o9), .o10(o31_o10), .o11(o31_o11), .o12(o31_o12), .o13(o31_o13));
 c736000047 u32(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o32_o0), .o1(o32_o1), .o2(o32_o2), .o3(o32_o3), .o4(o32_o4), .o5(o32_o5), .o6(o32_o6), .o7(o32_o7), .o8(o32_o8), .o9(o32_o9));
 c736000049 u33(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o33_o0), .o1(o33_o1), .o2(o33_o2), .o3(o33_o3), .o4(o33_o4), .o5(o33_o5), .o6(o33_o6), .o7(o33_o7), .o8(o33_o8), .o9(o33_o9), .o10(o33_o10), .o11(o33_o11));
 c736000052 u34(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o34_o0), .o1(o34_o1), .o2(o34_o2), .o3(o34_o3), .o4(o34_o4), .o5(o34_o5));
 c736000053 u35(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o35_o0), .o1(o35_o1), .o2(o35_o2), .o3(o35_o3), .o4(o35_o4), .o5(o35_o5), .o6(o35_o6), .o7(o35_o7), .o8(o35_o8), .o9(o35_o9), .o10(o35_o10), .o11(o35_o11));
 c736000054 u36(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o36_o0), .o1(o36_o1), .o2(o36_o2), .o3(o36_o3), .o4(o36_o4), .o5(o36_o5), .o6(o36_o6), .o7(o36_o7), .o8(o36_o8), .o9(o36_o9), .o10(o36_o10));
 c736000056 u37(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o37_o0), .o1(o37_o1), .o2(o37_o2), .o3(o37_o3), .o4(o37_o4), .o5(o37_o5), .o6(o37_o6), .o7(o37_o7), .o8(o37_o8), .o9(o37_o9), .o10(o37_o10), .o11(o37_o11), .o12(o37_o12), .o13(o37_o13), .o14(o37_o14));
 c736000057 u38(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o38_o0), .o1(o38_o1), .o2(o38_o2), .o3(o38_o3), .o4(o38_o4), .o5(o38_o5), .o6(o38_o6), .o7(o38_o7), .o8(o38_o8));
 c736000058 u39(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o39_o0), .o1(o39_o1), .o2(o39_o2), .o3(o39_o3), .o4(o39_o4), .o5(o39_o5), .o6(o39_o6), .o7(o39_o7), .o8(o39_o8), .o9(o39_o9), .o10(o39_o10), .o11(o39_o11));
 c736000059 u40(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o40_o0), .o1(o40_o1), .o2(o40_o2), .o3(o40_o3), .o4(o40_o4));
 c736000060 u41(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o41_o0), .o1(o41_o1), .o2(o41_o2), .o3(o41_o3), .o4(o41_o4), .o5(o41_o5), .o6(o41_o6), .o7(o41_o7), .o8(o41_o8), .o9(o41_o9), .o10(o41_o10), .o11(o41_o11));
 c736000061 u42(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o42_o0), .o1(o42_o1), .o2(o42_o2), .o3(o42_o3), .o4(o42_o4));
 c736000062 u43(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o43_o0), .o1(o43_o1), .o2(o43_o2), .o3(o43_o3), .o4(o43_o4), .o5(o43_o5), .o6(o43_o6));
 c736000065 u44(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o44_o0), .o1(o44_o1), .o2(o44_o2), .o3(o44_o3), .o4(o44_o4), .o5(o44_o5));
 c736000066 u45(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o45_o0), .o1(o45_o1), .o2(o45_o2), .o3(o45_o3), .o4(o45_o4), .o5(o45_o5), .o6(o45_o6), .o7(o45_o7), .o8(o45_o8), .o9(o45_o9), .o10(o45_o10), .o11(o45_o11), .o12(o45_o12), .o13(o45_o13), .o14(o45_o14), .o15(o45_o15), .o16(o45_o16), .o17(o45_o17));
 c736000067 u46(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o46_o0), .o1(o46_o1), .o2(o46_o2), .o3(o46_o3), .o4(o46_o4), .o5(o46_o5), .o6(o46_o6), .o7(o46_o7), .o8(o46_o8), .o9(o46_o9));
 c736000068 u47(.clk(clk), .s(s_), .a(a__7_0_), .b(b__7_0_), .cnt(cnt__1_0_), .o0(o47_o0), .o1(o47_o1), .o2(o47_o2), .o3(o47_o3), .o4(o47_o4), .o5(o47_o5), .o6(o47_o6), .o7(o47_o7), .o8(o47_o8), .o9(o47_o9), .o10(o47_o10), .o11(o47_o11), .o12(o47_o12));
endmodule
