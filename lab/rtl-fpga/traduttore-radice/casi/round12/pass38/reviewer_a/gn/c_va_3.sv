//C clk=2@0
module c_va_3(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10);
typedef struct packed {logic [2:0] h; logic [4:0] l;} m1_t; m1_t m1 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [4];
logic [7:0] m3 [2];
logic [7:0] m7 [3];
function automatic logic [7:0] f8(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m7[1] : f8(n-2'd1, x + m7[2]); endfunction
always_ff @(posedge clk) if (s) m1[0][3:0] <= 4'({b[3:0],b[7:4]}); else m1[0][7:4] <= 4'(b);
always_ff @(posedge clk) m1[1] <= ((b & 8'h63) | (b & 8'hdc));
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = ((m3[1] & m2[0]) & b); t5 = m2[1]; for (int i6=0;i6<cnt;i6++) begin t4 = 8'(m3[1]); end t5 = 8'(((t5 ^ m3[0]) - (m2[1] ^ b))); t5 = (s ? (m2[3] | m2[1]) : m3[0]); m2[0] = {m2[0][3:0],m2[0][7:4]}; m2[3] = t4; end
always_ff @(posedge clk) begin logic [7:0] t9, t10; t9 = ((m7[2] | m7[2]) - m7[1]); t10 = ((m7[0] | m7[2]) - b); for (int i11=0;i11<cnt;i11++) begin t9[3:0] = 4'({b[3:0],b[7:4]}); t9 = 8'(8'he4); m7[0][3:0] <= 4'(((m7[1] > 8'h52) ? (t10 ^ t10) : b)); end t9 = f8(2'd2, {b[3:0],b[7:4]}); for (int i12=0;i12<3;i12++) begin t10[7:4] = 4'(((s ? a : m1[0]) ^ m1[0])); m7[2] <= 8'(t9); m7[2][2] <= 1'({b[3:0],b[7:4]}); end m7[1] <= 8'((t9[3] ? m7[1] : m7[0])); m7[2][2] <= 1'(((b[3] ? m7[0] : a) & (m1[1] ^ m7[0]))); m7[0] <= t10; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
assign o5 = m2[3];
assign o6 = m3[0];
assign o7 = m3[1];
assign o8 = m7[0];
assign o9 = m7[1];
assign o10 = m7[2];
endmodule
