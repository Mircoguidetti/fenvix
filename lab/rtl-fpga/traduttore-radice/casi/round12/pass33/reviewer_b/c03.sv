module merge #(parameter N = 8, W = 6)(input [N-1:0][W-1:0] i, output [N-1:0][W-1:0] o);
  generate if (N == 1) assign o = i; else if (N == 2) assign o = i[0] > i[1] ? {i[0], i[1]} : i; else begin : g wire [N/2-1:0][W-1:0] a, b, c, d; merge #(N/2, W) x(i[N/2-1:0], a), y(i[N-1:N/2], b);
    genvar k; for (k = 0; k < N/2; k = k + 1) begin : m wire s = a[k] < b[N/2-1-k]; assign c[k] = s ? a[k] : b[N/2-1-k]; assign d[k] = s ? b[N/2-1-k] : a[k]; end merge #(N/2, W) p(c, o[N/2-1:0]), q(d, o[N-1:N/2]); end endgenerate
endmodule
module t(input clk, en, input [47:0] d, output reg [47:0] q, output [2:0] med); wire [7:0][5:0] s; merge m(d, s); always @(posedge clk) if (en) q <= s; assign med = s[3] - s[4]; endmodule
