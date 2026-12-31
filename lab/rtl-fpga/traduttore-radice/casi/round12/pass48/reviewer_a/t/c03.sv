// bitonic sort of 64 structs, one tick; benes network 64
typedef struct packed {logic [15:0] k; logic [7:0] i;} e_t;
module t #(LN=6, N=1<<LN)(input logic clk, input e_t [N-1:0] x, output e_t [N-1:0] y, input logic [2*LN-2:0][N/2-1:0] sw, output e_t [N-1:0] z);
  e_t s [N]; 
  always_comb begin for (int i = 0; i < N; i++) s[i] = x[i]; for (int p = 0; p < LN; p++) for (int q = p; q >= 0; q--) for (int i = 0; i < N; i++) if (((i >> q) & 1) == 0) begin if ((((i >> (p+1)) & 1) == 1) == (s[i].k < s[i + (1 << q)].k)) {s[i], s[i + (1<<q)]} = {s[i + (1<<q)], s[i]}; end end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) y[i] <= s[i];
  e_t [N-1:0] b [2*LN]; assign b[0] = x; for (genvar g = 0; g < 2*LN-1; g++) begin localparam H = g < LN ? LN - 1 - g : g - LN + 1; for (genvar i = 0; i < N/2; i++) begin localparam A = ((i >> H) << (H+1)) | (i & ((1 << H) - 1)), B = A | (1 << H); assign {b[g+1][A], b[g+1][B]} = sw[g][i] ? {b[g][B], b[g][A]} : {b[g][A], b[g][B]}; end end
  always_ff @(posedge clk) z <= b[2*LN-1];
endmodule
