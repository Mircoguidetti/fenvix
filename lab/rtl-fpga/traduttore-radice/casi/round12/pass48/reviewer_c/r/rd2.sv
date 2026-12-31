// barrel shifter in stages over lanes, registered rows, variable lane index
module t #(parameter N = 128, W = 16, S = $clog2(N)) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [S-1:0] sh, input logic [S-1:0] rot, output logic [N-1:0][W-1:0] q, r);
  logic [N-1:0][W-1:0] st [S+1]; logic [S-1:0] ss [S+1];
  always_ff @(posedge clk) begin st[0] <= d; ss[0] <= sh; for (int s = 0; s < S; s++) begin ss[s+1] <= ss[s]; for (int k = 0; k < N; k++) st[s+1][k] <= st[s][(k + (ss[s][s] ? (1 << s) : 0)) % N]; end q <= st[S];
    for (int k = 0; k < N; k++) r[S'(k + rot)] <= d[k]; end
endmodule
