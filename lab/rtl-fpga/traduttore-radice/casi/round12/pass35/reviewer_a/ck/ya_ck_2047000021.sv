//C clk=2
module case_2047000021(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk) begin g[1][0] <= en; g[0][1] <= q0[0]; end
  always_latch if (m[u][0]) l = d[2];
  always_latch if (en) l2 = l;
  wire k = clk & l2;
  always @(posedge k) begin m[w] <= m[u] + d; if (l) m[u] <= m[w]; end
  always @(posedge g[1][0] iff g[1][0]) q0 <= m[w];
  always @(negedge g[0][1]) q1 <= m[u];
  always @(posedge k) q2 <= m[w];
  always @(posedge clk) b = q1;
  assign y = m[u]; endmodule
