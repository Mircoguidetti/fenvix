//C clk=2
module case_2047000009(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk or posedge rst) if (rst) begin g[u[0]][0] <= 0; g[0][1] <= 0; end else begin g[u[0]][0] <= en; g[0][1] <= q0[0]; end
  always_latch if (clk) l = g[u[0]][0];
  always_latch if (en) l2 = d[3];
  wire k = clk & l;
  always @(posedge k) begin m[w] <= d; if (l) m[u] <= m[w]; end
  always @(posedge k iff m[u][3]) q0 <= q1 + 1;
  always @(posedge clk iff en) q1 <= q0 ^ q2;
  always @(posedge k or posedge g[u[0]][0]) if (g[u[0]][0]) q2 <= 9; else q2 <= b;
  always @(posedge clk) b <= b + 1;
  assign y = b ^ q0; endmodule
