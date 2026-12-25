module arb #(parameter N=4)(input clk, rst_n, input [N-1:0] r, output logic [N-1:0] g); logic [N-1:0] p; wire [2*N-1:0] dr = {r, r}, dg = dr & ~(dr - {{N{1'b0}}, p}); assign g = dg[N-1:0] | dg[2*N-1:N];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 1; else if (|g) p <= {g[N-2:0], g[N-1]}; 
 `ifndef SYNTHESIS
 oh: assert property (@(posedge clk) disable iff (!rst_n) $onehot0(g)); 
 `endif
endmodule
module m3(input clk, rst_n, input [3:0][3:0] r, output [3:0][3:0] g, output logic [2:0] nb); arb a[3:0](.clk, .rst_n, .r, .g); always_comb nb = 3'($countones({|g[0], |g[1], |g[2], |g[3]})); endmodule
