// byte barrel shifter/aligner on N*8 bits, gather from two lines, with masks by comparison, funnel by log stages in an unpacked array of wide rows
module t13 #(parameter int N = `ifdef SZ `SZ `else 32 `endif) (input logic clk, input logic [N*8-1:0] a, b, input logic [$clog2(N)-1:0] s, input logic [$clog2(N):0] len, output logic [N*8-1:0] q, output logic [N-1:0] k);
  localparam int L = $clog2(N); logic [2*N*8-1:0] f [L+1]; assign f[0] = {b, a}; for (genvar i = 0; i < L; i++) assign f[i+1] = s[i] ? f[i] >> (8 << i) : f[i];
  logic [N-1:0] m; always_comb for (int i = 0; i < N; i++) m[i] = i < len; always_ff @(posedge clk) begin k <= m; for (int i = 0; i < N; i++) if (m[i]) q[8*i +: 8] <= f[L][8*i +: 8]; end
endmodule
