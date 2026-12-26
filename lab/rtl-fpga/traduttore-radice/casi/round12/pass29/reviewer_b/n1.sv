module n1_l #(parameter N = 2) (input c, input [6:0] d [N], output logic [6:0] q [N]); for (genvar g = 0; g < N; g++) always_ff @(posedge c) q[g] <= d[g]; endmodule
module n1 (input clk, input [6:0] a, output [6:0] y); logic [6:0] di [5], qo [5]; always_comb foreach (di[j]) di[j] = a ^ 7'(j); n1_l #(2) v0(clk, di[0:1], qo[0:1]); n1_l #(3) v1(clk, di[2:4], qo[2:4]); assign y = qo[0] ^ qo[1] ^ qo[2] ^ qo[4]; endmodule
module n2 (input clk, input [6:0] a, output [6:0] y); logic [6:0] di [5], qo [5]; always_comb foreach (di[j]) di[j] = a ^ 7'(j); n1_l #(5) v0(clk, di, qo); assign y = qo[0] ^ qo[1] ^ qo[2] ^ qo[4]; endmodule
module n3 (input clk, input [6:0] a, output [6:0] y); logic [6:0] di [5], qo [2], qp [3]; always_comb foreach (di[j]) di[j] = a ^ 7'(j); n1_l #(2) v0(clk, di[0:1], qo); n1_l #(3) v1(clk, di[2:4], qp); assign y = qo[0] ^ qo[1] ^ qp[2] ^ qp[0]; endmodule
module n4_l #(parameter N = 2) (input c, input [6:0] d, output logic [6:0] q [N]); for (genvar g = 0; g < N; g++) always_ff @(posedge c) q[g] <= d; endmodule
module n4 (input clk, input [6:0] a, output [6:0] y); logic [6:0] qo [4]; n4_l #(2) v0(clk, a, qo[0:1]); n4_l #(2) v1(clk, a, qo[2:3]); assign y = qo[0] ^ qo[1] ^ qo[2]; endmodule
module n5 (input clk, input [6:0] a, output [6:0] y); logic [6:0] qo [4]; n4_l #(4) v0(clk, a, qo); assign y = qo[0] ^ qo[1] ^ qo[2]; endmodule
module n6_l #(parameter N = 2) (input c, input [6:0] d, output logic [6:0] q [N]); always_comb begin q[0] = d; q[1] = ~d; end endmodule
module n6 (input clk, input [6:0] a, output [6:0] y); logic [6:0] qo [6]; n6_l #(2) v0(clk, a, qo[0:1]); n6_l #(2) v1(clk, a, qo[2:3]); n6_l #(2) v2(clk, a, qo[4:5]); assign y = qo[0] ^ qo[1] ^ qo[2]; endmodule
