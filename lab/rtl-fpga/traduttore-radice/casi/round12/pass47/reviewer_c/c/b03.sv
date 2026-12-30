// sparse unit: 64 bit mask, compress 64 lanes with prefix popcount, butterfly stages in arrays of rows
module b03 #(parameter int N = 64, W = 16) (input logic clk, rst_n, vld, input logic [N-1:0][W-1:0] d, input logic [N-1:0] m, output logic [N-1:0][W-1:0] q, output logic [$clog2(N):0] cnt, output logic ov);
  localparam int S = $clog2(N); logic [N-1:0][W-1:0] st [S+1]; logic [N-1:0][S:0] sh [S+1]; logic [N-1:0] vl [S+1];
  always_comb begin logic [S:0] z; z = 0; st[0] = d; vl[0] = m; for (int i = 0; i < N; i++) begin sh[0][i] = z; z += (S+1)'(!m[i]); end
    for (int s = 0; s < S; s++) begin st[s+1] = 'x; sh[s+1] = '0; vl[s+1] = '0;
      for (int i = 0; i < N; i++) if (vl[s][i]) begin if (sh[s][i][s]) begin st[s+1][i-(1<<s)] = st[s][i]; sh[s+1][i-(1<<s)] = sh[s][i]; vl[s+1][i-(1<<s)] = 1; end else begin st[s+1][i] = st[s][i]; sh[s+1][i] = sh[s][i]; vl[s+1][i] = 1; end end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= 0; cnt <= 0; end else begin ov <= vld; if (vld) begin cnt <= $countones(m); for (int i = 0; i < N; i++) q[i] <= vl[S][i] ? st[S][i] : '0; end end
endmodule
