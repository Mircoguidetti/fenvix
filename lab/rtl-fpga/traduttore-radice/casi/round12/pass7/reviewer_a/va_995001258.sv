//C clk=2@0
module case_995001258(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11);
logic [7:0] m1 [3];
function automatic logic [7:0] f2(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m1[2] : f2(n-2'd1, x + m1[1]); endfunction
typedef struct packed {logic [2:0] h; logic [4:0] l;} m8_t; m8_t m8 [2];
logic [7:0] m9 [3];
logic [7:0] m14 [4];
always_ff @(posedge clk) if (s) m1 <= '{default:0}; else begin logic [7:0] t3, t4; t3 = 8'h8a; t4 = ((b > 8'hf4) ? (m1[0] ^ m1[1]) : (a & b)); /*verilator unroll_disable*/ for (int i5=0;i5<3;i5++) begin m1[0] <= 8'({t3[3:0],t3[7:4]}); t3[2] = 1'((8'hb5 - m1[0])); t4 = 8'((a[0] ? a : (b & m1[2]))); end if (t4[0]) begin m1[2] <= 8'(8'hae); /*verilator unroll_disable*/ for (int i6=0;i6<3;i6++) begin m1[0] <= 8'((t4 & (m1[0] - a))); m1[1] <= 8'(m1[2]); t3[3:0] = 4'(({t3[3:0],t3[7:4]} | m1[2])); end m1[1] <= 8'((a | {m1[0][3:0],m1[0][7:4]})); end else begin /*verilator unroll_disable*/ for (int i7=0;i7<3;i7++) begin m1[1][3:0] <= 4'(((8'hb6 ^ m1[2]) - (t3 ^ t3))); t3 = 8'((t3 + (m1[1] & m1[0]))); m1[2] <= 8'(m1[0]); end t4[2] = 1'((m1[2] | (t3[3] ? 8'he2 : m1[0]))); m1[1] <= 8'(((m1[2][6] ? m1[0] : t4) | (m1[1] & m1[2]))); end m1[0] <= t4; end
always_ff @(posedge clk) begin logic [7:0] t10, t11; t10 = 8'hae; t11 = ((a + m9[2]) + (m9[2] ^ a)); t11 = 8'((m8[0] & {m9[1][3:0],m9[1][7:4]})); for (int i12=0;i12<cnt;i12++) begin t10 = 8'(((m8[0] ^ m1[2]) + t10)); t11[2] = 1'(((m9[2] & m1[0]) | (m8[1] + m9[1]))); m8[0] <= 8'((a[6] ? t10 : (m9[0] & a))); end for (int i13=0;i13<3;i13++) begin m9[0][7:4] <= 4'((t11 + {m8[1][3:0],m8[1][7:4]})); m9[0][3:0] <= 4'(8'hbe); end m9[0][7:4] <= 4'((m9[1] + m9[2])); m9[0] <= t10; end
always_latch begin if (b[1]) m14[0] = (s ? (m9[2] ^ m1[2]) : (m8[0] & m1[0])); if (a[0]) m14[1] = ({m1[2][3:0],m1[2][7:4]} - (b ^ m1[0])); if (a[0]) m14[2] = m8[1]; if (b[1]) m14[3] = ((m8[0] | m1[1]) | 8'hc0); end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m8[0];
assign o4 = m8[1];
assign o5 = m9[0];
assign o6 = m9[1];
assign o7 = m9[2];
assign o8 = m14[0];
assign o9 = m14[1];
assign o10 = m14[2];
assign o11 = m14[3];
endmodule
