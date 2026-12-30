module chk(input clk, input [3:0] c, output logic [3:0] n); always_ff @(posedge clk) n <= n + (c==3); endmodule
module cnt(input clk, output logic [3:0] c); always_ff @(posedge clk) c <= c+1; endmodule
module f12(input clk, output [3:0] c, n); cnt u(clk,c); bind cnt chk k(.clk(clk),.c(c),.n()); assign n = u.k.n; endmodule
