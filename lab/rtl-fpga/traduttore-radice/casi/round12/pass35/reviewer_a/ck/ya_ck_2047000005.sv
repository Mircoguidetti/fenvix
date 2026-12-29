//C clk=2
module case_2047000005(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk) begin g[u[0]][0] <= en; g[0][1] <= en; end
  always_latch if (clk) l = m[w][1];
  always_latch if (!clk) l2 = l;
  wire k = g[0][1];
  always @(posedge clk) begin m[w] <= m[u] + d; if (d[0]) m[u] <= m[w]; end
  always @(posedge k) q0 <= b;
  always @(posedge clk iff m[u][3]) q1 <= d;
  always @(posedge k or posedge g[u[0]][0]) if (g[u[0]][0]) q2 <= 9; else q2 <= q2 + d;
  always @(posedge clk) b <= q1;
  assign y = {l,l2,k,en}; endmodule
