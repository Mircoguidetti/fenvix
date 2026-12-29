//C clk=2,ck2=2
module case_2047000003(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk or posedge rst) if (rst) begin g[1][0] <= 0; g[u[0]][0] <= 0; end else begin g[1][0] <= ~g[1][0]; g[u[0]][0] <= en ^ d[1]; end
  always_latch if (!g[u[0]][0]) l = ^q1;
  always_latch if (g[u[0]][0]) l2 = d[3];
  wire k = g[u[0]][0];
  always @(posedge ck2) begin m[w] <= m[u] + d; if (d[0]) m[u] <= q1; end
  always @(negedge g[1][0]) q0 <= m[w];
  always @(posedge clk iff l) q1 <= b;
  always @(posedge ck2 or negedge l) if (!l) q2 <= 0; else q2 <= m[w];
  always @(posedge clk) b <= b + 1;
  assign y = {l,l2,k,en}; endmodule
