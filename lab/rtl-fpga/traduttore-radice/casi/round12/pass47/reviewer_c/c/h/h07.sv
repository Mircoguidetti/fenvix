// float32 to int8 with round, batch 64, and layer norm: mean, var, long sums, signed/unsigned
module h07 #(parameter int N = 64) (input logic clk, rst_n, iv, input logic [N-1:0][31:0] f, output logic signed [N-1:0][7:0] q, output logic signed [31:0] mean, output logic [47:0] var_, output logic ov);
  function automatic logic signed [15:0] f2i(input logic [31:0] x); logic [23:0] m; logic [39:0] s; logic signed [16:0] r; int e; e = int'(x[30:23]) - 127; m = {1'b1, x[22:0]}; if (x[30:23] == 0 || e < -9) return '0; if (e > 6) return x[31] ? 16'sh8000 : 16'sh7fff; s = {m, 16'b0} >> (31 - (e + 8) ); r = 17'(s[39:0] >> 8) & 17'hffff; r = $signed({1'b0, r[15:0]}); return x[31] ? 16'(-r) : 16'(r); endfunction
  logic signed [N-1:0][15:0] v; logic v1, v2; logic signed [21:0] sm; logic [37:0] sq;
  always_comb begin sm = '0; sq = '0; for (int i = 0; i < N; i++) begin sm += 22'($signed(v[i])); sq += 38'(32'($signed(v[i]) * $signed(v[i]))); end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {v1, v2} <= '0; mean <= '0; var_ <= '0; end else begin v1 <= iv; v2 <= v1; if (iv) for (int i = 0; i < N; i++) v[i] <= f2i(f[i]); if (v1) begin mean <= 32'(sm / N); var_ <= 48'(sq / N) - 48'((44'(sm) * 44'(sm)) / (N * N)); end end
  always_ff @(posedge clk) if (v1) for (int i = 0; i < N; i++) q[i] <= $signed(v[i]) > 127*256 ? 8'sd127 : 8'(($signed(v[i]) + 16'sd128) >>> 8);
  assign ov = v2;
endmodule
