//C clk=2,ck2=2
module case_2047000011(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg g [0:3]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk or posedge rst) if (rst) begin g[3] = 0; g[1] = 0; end else begin g[3] = en; g[1] = m[w][0]; end
  always_latch if (clk) l = g[3];
  always_latch if (en) l2 = m[w][2];
  wire k = g[3];
  always @(negedge k) begin m[w] <= m[u] + d; if (d[0]) m[u] <= m[w]; end
  always @(posedge k) q0 <= q0 + 1;
  always @(posedge k) q1 <= b;
  always @(posedge clk or posedge g[3]) if (g[3]) q2 <= 9; else q2 <= q2 + d;
  always @(posedge clk) b = q1;
  assign y = m[u]; endmodule
