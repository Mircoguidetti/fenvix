`define SZ 3
// softmax with log2 domain: max tree by recursive module with struct types, subtraction, 2^-x table by generate, integer division unit pipelined
module maxt #(parameter int N = 8, W = 16) (input logic signed [N-1:0][W-1:0] x, output logic signed [W-1:0] m, output logic [$clog2(N > 1 ? N : 2)-1:0] ix);
  if (N == 1) begin : l assign m = x[0], ix = '0; end
  else begin : r localparam int H = N / 2; logic signed [W-1:0] a, b; logic [$clog2(H > 1 ? H : 2)-1:0] ia, ib; maxt #(H, W) u (.x(x[H-1:0]), .m(a), .ix(ia)); maxt #(N - H, W) v (.x(x[N-1:H]), .m(b), .ix(ib)); assign m = b > a ? b : a; if (H > 1) assign ix = b > a ? {1'b1, ib} : {1'b0, ia}; else assign ix = b > a; end
endmodule
module c06 #(parameter int N = `ifdef SZ `SZ `else 8 `endif) (input logic clk, input logic signed [N-1:0][15:0] x, output logic [N-1:0][7:0] p, output logic [$clog2(N)-1:0] am);
  logic signed [15:0] m, m1; logic [$clog2(N)-1:0] ix, i1, i2; logic signed [N-1:0][15:0] x1; logic [N-1:0][15:0] e; logic [15+$clog2(N):0] s, s2; logic [N-1:0][15:0] e2;
  function automatic logic [15:0] p2(input logic [3:0] f); int unsigned u; u = 65535; for (int i = 0; i < 16; i++) if (i < f) u = u * 62757 / 65536; return u[15:0]; endfunction
  maxt #(N, 16) t (.x, .m, .ix);
  for (genvar i = 0; i < N; i++) begin : g logic [16:0] d; assign d = 17'(m1) - 17'($signed(x1[i])); always_ff @(posedge clk) begin e[i] <= d[16:8] != 0 ? 16'd0 : p2(d[3:0]) >> d[7:4]; e2[i] <= e[i]; p[i] <= s2 == 0 ? 8'd0 : 8'((24'(e2[i]) * 24'd255) / s2[15+$clog2(N):0]); end end
  always_comb begin s = '0; foreach (e[i]) s += e[i]; end
  always_ff @(posedge clk) begin x1 <= x; m1 <= m; i1 <= ix; i2 <= i1; am <= i2; s2 <= s; end
endmodule
