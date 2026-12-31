// stages with rows of at most 64 bits: 8 lanes of 8 bits
module v9 #(parameter N=8)(input logic clk, input logic [N-1:0] keep, input logic [N-1:0][8:0] d, output logic [N-1:0][8:0] q);
  logic [N-1:0][8:0] x [4]; logic [N-1:0][2:0] gap [4];
  always_comb begin gap[0] = '0; for (int i = 1; i < N; i++) gap[0][i] = gap[0][i-1] + 3'(!keep[i-1]); x[0] = d;
    for (int l = 0; l < 3; l++) begin x[l+1] = '0; gap[l+1] = '0; for (int i = 0; i < N; i++) begin automatic int t = gap[l][i][l] ? i - (1 << l) : i; if (t >= 0) begin x[l+1][t] |= x[l][i]; gap[l+1][t] |= gap[l][i]; end end end end
  always_ff @(posedge clk) q <= x[3];
endmodule
