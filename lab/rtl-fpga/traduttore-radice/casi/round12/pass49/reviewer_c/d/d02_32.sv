//C d02 clk=2
// transpose buffer N x N, ping-pong, write rows read columns, and in-place transposition
module d02 #(parameter N = 32, W = 8)(input clk, rst_n, input we, input [N-1:0][W-1:0] d, input rd, output logic [N-1:0][W-1:0] q, output logic v, input tr, input [N-1:0][N-1:0][W-1:0] full, output logic [W-1:0] diag);
  logic [W-1:0] b [2][N][N]; logic ws, rs; logic [$clog2(N)-1:0] wi, ri; logic [1:0] f; logic [N-1:0][N-1:0][W-1:0] t;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ws <= 0; rs <= 0; wi <= 0; ri <= 0; f <= 0; v <= 0; end else begin
    v <= rd & f[rs];
    if (we & ~f[ws]) begin for (int j = 0; j < N; j++) b[ws][wi][j] <= d[j]; wi <= wi + 1; if (wi == N-1) begin f[ws] <= 1; ws <= ~ws; end end
    if (rd & f[rs]) begin for (int i = 0; i < N; i++) q[i] <= b[rs][i][ri]; ri <= ri + 1; if (ri == N-1) begin f[rs] <= 0; rs <= ~rs; end end
  end
  always_ff @(posedge clk) if (tr) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) t[i][j] <= t[j][i]; else if (we) t <= full;
  assign diag = t[wi][ri];
endmodule
