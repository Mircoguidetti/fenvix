//N
// round12/pass20/reviewer_c/g/recname.sv t_recname
module case_1627005026(input ck_m, input clk, input [7:0] a, output logic [7:0] o, p); wire [15:0] k = 16'hf731; function automatic [7:0] f(input [7:0] k); f = k[0] ? k : k[7:1] == 0 ? 8'd1 : f(k >> 1); endfunction always_ff @(posedge clk) if (a[0]) o <= a; else o <= k[12 +: 8]; always_latch if (ck_m)  p <= f(a); endmodule

