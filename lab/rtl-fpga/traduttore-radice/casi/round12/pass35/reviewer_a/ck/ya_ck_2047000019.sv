//C clk=2
module case_2047000019(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [3:0] g; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk) begin g[2] <= en ^ d[1]; g[w] <= q0[0]; end
  always_latch if (!g[w]) l = ^q1;
  always_latch if (en) l2 = l;
  wire k = clk & g[2];
  always @(posedge clk) begin m[w] <= q0; if (d[0]) m[u] <= m[w]; end
  always @(posedge g[2]) q0 <= q1 + 1;
  always @(posedge k) q1 <= q1 + d;
  always @(posedge clk or posedge rst) if (rst) q2 <= 3; else q2 <= q2 + d;
  always @(posedge clk) b = m[u];
  assign y = m[u]; endmodule
