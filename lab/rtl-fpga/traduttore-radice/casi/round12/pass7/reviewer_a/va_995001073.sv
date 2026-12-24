//C clk=2@0
module case_995001073(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [7:0] o6, output logic [7:0] o7, output logic [7:0] o8);
logic [7:0] m1 [4];
logic [7:0] m2 [3];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m1[2] : f3(n-2'd1, x + m1[1]); endfunction
logic [7:0] m7 [2];
function automatic logic [7:0] f8(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m7[1] : f8(n-2'd1, x + m7[1]); endfunction
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = {m1[3][3:0],m1[3][7:4]}; t5 = ({m2[1][3:0],m2[1][7:4]} & (a & a)); if (m2[0][7]) begin m1[1] <= 8'(m2[2]); t5 = 8'(((t4 & m2[1]) - (m1[3] - m1[3]))); t4 = f3(2'd1, (t5 + m1[2])); end if ((m2[1] > 8'ha3)) begin m1[1][3:0] <= 4'(m2[0]); end else begin for (int i6=0;i6<cnt;i6++) begin m1[3] <= 8'(m2[0]); end t5[2] = 1'((8'h7f - (m2[1] | m1[2]))); end m1[0] <= 8'({b[3:0],b[7:4]}); m2[0] <= 8'(b); m2[1] <= t4; end
always_ff @(posedge clk) if (s) m7 <= '{default:0}; else begin logic [7:0] t9, t10; t9 = ((m7[0] & a) + (8'hfc - m1[3])); t10 = 8'h2d; if (s) begin t9 = 8'(m7[1]); if (b[3]) begin t9 = 8'({t10[3:0],t10[7:4]}); m7[0][2] <= 1'((b[3] ? (t9 & m7[1]) : {b[3:0],b[7:4]})); end end if (s) begin m7[0][7:4] <= 4'((8'hc5 - (m1[1] + b))); end else begin m7[0] <= 8'(((b[3] ? 8'h06 : m1[1]) - {m2[1][3:0],m2[1][7:4]})); m7[0][7:4] <= 4'(m1[2]); m7[1] <= 8'(({m1[1][3:0],m1[1][7:4]} + m2[2])); end m7[1] <= t10; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m1[3];
assign o4 = m2[0];
assign o5 = m2[1];
assign o6 = m2[2];
assign o7 = m7[0];
assign o8 = m7[1];
endmodule
