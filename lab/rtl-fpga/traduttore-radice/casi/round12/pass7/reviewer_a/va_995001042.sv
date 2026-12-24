//C clk=2@0
module case_995001042(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [2];
typedef struct packed {logic [2:0] h; logic [4:0] l;} m2_t; m2_t m2 [3];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[1] : f3(n-2'd1, x + m2[2]); endfunction
always_ff @(posedge clk) if (s) m1[0][3:0] <= 4'((b[3] ? (b[3] ? a : a) : 8'h6f)); else m1[0][7:4] <= 4'((8'h98 ^ a));
always_ff @(posedge clk) if (s) m1[1][3:0] <= 4'((b - (b | a))); else m1[1][7:4] <= 4'(8'ha2);
always_ff @(posedge clk) begin logic [7:0] t4, t5; t4 = ((8'h09 + a) | {m2[0][3:0],m2[0][7:4]}); t5 = ((a + m1[0]) ^ m2[2]); m2[1][7:4] <= 4'(((t4 | t5) + m2[0])); t4 = f3(2'd1, m1[0]); if (m2[0][1]) begin t5 = 8'(((t5 & m1[0]) + t5)); end else begin m2[2][3:0] <= 4'(m2[2]); t5 = 8'(((m2[0] & m1[1]) + (m2[2] ^ 8'h11))); if (b[3]) begin m2[2] <= 8'({m1[0][3:0],m1[0][7:4]}); t5 = 8'({m1[0][3:0],m1[0][7:4]}); t5 = 8'(m1[1]); end else begin m2[1] <= 8'(m2[0]); t5 = 8'((m2[0] + (t4 | a))); t5 = 8'(t4); end end if (s) begin if (b[3]) begin m2[2] <= 8'({a[3:0],a[7:4]}); end else begin m2[1][7:4] <= 4'(((t5[5] ? 8'h26 : t4) - t4)); end m2[2] <= 8'(a); if ((m1[0] > 8'hdf)) begin t4[2] = 1'(t5); m2[2] <= 8'(m2[2]); m2[2][3:0] <= 4'((b[3] ? {t5[3:0],t5[7:4]} : {a[3:0],a[7:4]})); end end m2[0] <= t4; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m2[0];
assign o3 = m2[1];
assign o4 = m2[2];
endmodule
