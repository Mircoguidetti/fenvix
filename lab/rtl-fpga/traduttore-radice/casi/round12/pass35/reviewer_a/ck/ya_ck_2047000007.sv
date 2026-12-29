//C clk=2,ck2=10@3
module case_2047000007(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge ck2 or posedge rst) if (rst) begin g[u[0]][0] <= 0; g[1][0] <= 0; end else begin g[u[0]][0] <= d[0]; g[1][0] <= m[w][0]; end
  always_latch if (g[u[0]][0]) l = ^q1;
  always_latch if (en) l2 = g[u[0]][0];
  wire k = ck2 & g[u[0]][0];
  always @(posedge clk) begin m[w] <= q0; if (en) m[u] <= q1; end
  always @(posedge g[1][0]) q0 <= d;
  always @(negedge k iff m[u][3]) q1 <= m[u];
  always @(posedge k or posedge g[u[0]][0]) if (g[u[0]][0]) q2 <= 9; else q2 <= b;
  always @(posedge clk) b = b + 1;
  assign y = b ^ q0; endmodule
