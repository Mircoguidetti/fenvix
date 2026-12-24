//C clk=2@0
module case_995001113(input clk, s, input [7:0] a, b, input [1:0] cnt, output logic [7:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [7:0] o3, output logic [7:0] o4);
logic [7:0] m1 [3];
logic [7:0] m2 [2];
function automatic logic [7:0] f3(input [1:0] n, input [7:0] x); return n == 0 ? x ^ m2[0] : f3(n-2'd1, x + m2[1]); endfunction
always_comb begin m1[0] = (s ? (a - a) : 8'hdb); m1[1] = (b & (a ^ b)); m1[2] = (8'hf1 - (a & b)); m1[1][7:4] = 4'((b[3] ? (m1[1] | m1[2]) : (8'h0a - m1[0]))); end
always_ff @(posedge clk) if (s) m2 <= '{default:0}; else begin logic [7:0] t4, t5; t4 = 8'ha1; t5 = ((m2[1] & 8'h78) & (m2[0] ^ m2[0])); if (b[3]) begin /*verilator unroll_disable*/ for (int i6=0;i6<3;i6++) begin m2[1][3:0] <= 4'({t5[3:0],t5[7:4]}); m2[0] <= 8'((t4 & (t4 + t5))); end end else begin m2[0][3:0] <= 4'(8'h39); m2[0][7:4] <= 4'((m2[1] & (m2[1] & t4))); t4 = f3(2'd1, {a[3:0],a[7:4]}); end m2[1] <= 8'(t4); m2[0] <= 8'(t5); m2[1] <= t4; end
assign o0 = m1[0];
assign o1 = m1[1];
assign o2 = m1[2];
assign o3 = m2[0];
assign o4 = m2[1];
endmodule
