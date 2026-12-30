// OR crossbar, 128 bits a lane: the place written, o, is only the counter of the loop
module f1_xbar #(parameter int N = 8) (input logic clk, input logic [N-1:0][N-1:0] g, input logic [127:0] d [N], output logic [127:0] q [N]);
  logic [127:0] y [N];
  always_comb for (int o = 0; o < N; o++) begin y[o] = '0; for (int i = 0; i < N; i++) if (g[o][i]) y[o] = y[o] | d[i]; end
  always_ff @(posedge clk) for (int o = 0; o < N; o++) q[o] <= y[o];
endmodule
