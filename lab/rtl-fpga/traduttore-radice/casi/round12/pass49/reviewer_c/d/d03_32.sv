//C d03 clk=2
// histogram / scatter-add with conflicts solved by blocking accumulation, N lanes, 256 bins
module d03 #(parameter N = 32, B = 64, W = 16)(input clk, rst_n, input [N-1:0] v, input [N-1:0][$clog2(B)-1:0] i, input signed [N-1:0][7:0] d, input clr, input [$clog2(B)-1:0] ra, output logic signed [W-1:0] q, output logic [N-1:0] cf);
  logic signed [W-1:0] h [B];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int k = 0; k < B; k++) h[k] = '0; else begin
    if (clr) for (int k = 0; k < B; k++) h[k] = '0;
    for (int l = 0; l < N; l++) if (v[l]) h[i[l]] = h[i[l]] + W'(signed'(d[l]));
  end
  assign q = h[ra];
  always_comb for (int a = 0; a < N; a++) begin cf[a] = 0; for (int b = 0; b < a; b++) if (v[a] && v[b] && i[a] == i[b]) cf[a] = 1; end
endmodule
