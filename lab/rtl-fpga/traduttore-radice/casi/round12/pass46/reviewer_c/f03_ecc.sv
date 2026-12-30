// SECDED on 256 bits, made of 4 x 64, matrix built by a constant function, scrubber, error injection
package ecc; localparam K = 64, P = 8;
  typedef logic [P-1:0][K-1:0] mat_t;
  function automatic mat_t build(); int n; n = 0; build = '0; for (int v = 1; v < 256 && n < K; v++) if ($countones(8'(v)) == 3 || ($countones(8'(v)) == 5 && v > 200)) begin for (int p = 0; p < P; p++) build[p][n] = v[p]; n++; end endfunction
  localparam mat_t H = build();
  function automatic logic [P-1:0] chk(logic [K-1:0] d); for (int p = 0; p < P; p++) chk[p] = ^(d & H[p]); endfunction
endpackage
module f03 import ecc::*; #(parameter L = 4, A = 6) (input logic clk, rst_n, we, re, input logic [A-1:0] a, input logic [L*K-1:0] d, input logic [L-1:0][71:0] inj, output logic [L*K-1:0] q, output logic [L-1:0] sbe, dbe, output logic [15:0] cnt);
  logic [L-1:0][71:0] mem [1<<A], rq, w; logic rv;
  for (genvar i = 0; i < L; i++) begin : g
    logic [7:0] syn; logic [63:0] fix;
    assign w[i] = {chk(d[K*i +: K]), d[K*i +: K]} ^ inj[i]; assign syn = chk(rq[i][63:0]) ^ rq[i][71:64];
    for (genvar b = 0; b < K; b++) begin : gb wire [7:0] col = {H[7][b], H[6][b], H[5][b], H[4][b], H[3][b], H[2][b], H[1][b], H[0][b]}; assign fix[b] = syn == col; end
    assign q[K*i +: K] = rq[i][63:0] ^ fix, sbe[i] = rv & ^syn, dbe[i] = rv & |syn & ~^syn;
  end
  always_ff @(posedge clk) begin if (we) mem[a] <= w; if (re) rq <= mem[a]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv <= 0; cnt <= 0; end else begin rv <= re; if (|sbe && ~&cnt) cnt <= cnt + 16'($countones(sbe)); end
endmodule
