module t #(parameter N = 32, W = 512) (input logic clk, input logic [N-1:0][15:0] c, input logic [N-1:0][3:0] l, input logic v, output logic [W-1:0] q, output logic [$clog2(W):0] n, input logic [W-1:0] s, output logic [N-1:0][15:0] y);
  always_ff @(posedge clk) if (v) begin automatic logic [W-1:0] o = '0; automatic logic [$clog2(W):0] p = '0; for (int i = 0; i < N; i++) begin o |= W'(c[i] & ((16'd1 << l[i]) - 16'd1)) << p; p += l[i]; end q <= o; n <= p; end
  always_ff @(posedge clk) begin automatic logic [$clog2(W)-1:0] p = '0; for (int i = 0; i < N; i++) begin automatic logic [3:0] h; h = s[p +: 4]; y[i] <= 16'(s[(p + 4) +: 16] & ((16'd1 << h) - 16'd1)); p += 4 + h; end end
endmodule
