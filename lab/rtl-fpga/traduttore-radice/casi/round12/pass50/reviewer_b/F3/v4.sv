// lanes that move by 1, 2, 4 places in stages, each stage a row of an array; the same as t6 with less
module v4 #(parameter N=16)(input logic clk, input logic [N-1:0] keep, input logic [N-1:0][11:0] d, output logic [N-1:0][11:0] q);
  logic [N-1:0][11:0] x [5]; logic [N-1:0][3:0] gap [5];
  always_comb begin gap[0] = '0; for (int i = 1; i < N; i++) gap[0][i] = gap[0][i-1] + 4'(!keep[i-1]); x[0] = d;
    for (int l = 0; l < 4; l++) begin x[l+1] = '0; gap[l+1] = '0; for (int i = 0; i < N; i++) begin automatic int t = gap[l][i][l] ? i - (1 << l) : i; if (t >= 0) begin x[l+1][t] |= x[l][i]; gap[l+1][t] |= gap[l][i]; end end end end
  always_ff @(posedge clk) q <= x[4];
endmodule
