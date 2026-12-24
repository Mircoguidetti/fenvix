//C clk=2@0
module case_995001291(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8, output logic [7:0] o9, output logic [7:0] o10, output logic [7:0] o11, output logic [7:0] o12);
logic [7:0] m1 [4];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
logic [7:0] m3 [3];
logic [7:0] m4 [3];
function automatic logic [7:0] f5(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m4[2] : f5(n-2'd1, x + m4[1]); endfunction
always_latch begin if (b[1]) m1[0] = (b - (b ^ b)); if (s) m1[1] = (s ? 8'h9e : b); if (s) m1[2] = (8'h2e + (b + a)); if (a[0]) m1[3] = a; end
always_latch begin if (s) m2[0] = m1[2]; if (b[1]) m2[1] = (b[3] ? {m1[3][3:0],m1[3][7:4]} : m1[0]); if (b[1]) m2[2] = ({m1[2][3:0],m1[2][7:4]} & a); end
always_latch begin if (b[1]) m3[0] = ((m2[0] & m1[2]) + m1[1]); if (s) m3[1] = m2[1]; if (s) m3[2] = m1[0]; end
always_ff @(posedge clk) if (s) m4 <= '{default:0}; else begin logic [7:0] t6, t7; t6 = {m4[0][3:0],m4[0][7:4]}; t7 = (s ? m3[1] : (m3[2] | m3[2])); for (int i8=0;i8<3;i8++) begin t6[7:4] = 4'(({m3[1][3:0],m3[1][7:4]} + m1[0])); m4[1][2] <= 1'({m2[0][3:0],m2[0][7:4]}); end t6 = f5(2'd2, {m2[0][3:0],m2[0][7:4]}); t7 = f5(2'd2, (t7 ^ ((a > 8'hc6) ? m3[1] : m2[0]))); t7[2] = 1'({m1[0][3:0],m1[0][7:4]}); m4[1] <= 8'(m4[0]); m4[0] <= t6; end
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
assign o10 = m4[0];
assign o11 = m4[1];
assign o12 = m4[2];
endmodule
