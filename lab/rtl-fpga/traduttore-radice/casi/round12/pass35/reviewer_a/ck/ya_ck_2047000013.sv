//C clk=2,ck2=6@1
module case_2047000013(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk) begin g[1][0] <= m[w][0]; g[u[0]][0] <= en; end
  always_latch if (clk) l = m[w][1];
  always_latch if (!ck2) l2 = d[3];
  wire k = ck2 & g[1][0];
  always @(posedge clk) begin m[w] <= d; if (d[0]) m[u] <= ~d; end
  always @(negedge g[u[0]][0] iff g[1][0]) q0 <= d;
  always @(posedge clk) q1 <= d;
  always @(posedge k or posedge g[1][0]) if (g[1][0]) q2 <= 9; else q2 <= q2 + d;
  always @(posedge clk) b = m[u];
  assign y = m[u]; endmodule
