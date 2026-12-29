//C clk=2,ck2=2
module case_2047000008(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk) begin g[u[0]][0] = en ^ d[1]; g[0][1] = q0[0]; end
  always_latch if (!g[0][1]) l = b[0];
  always_latch if (g[0][1]) l2 = l;
  wire k = g[u[0]][0];
  always @(posedge k) begin m[w] <= d; if (l) m[u] <= q1; end
  always @(negedge k) q0 <= q0 + 1;
  always @(negedge g[0][1]) q1 <= d;
  always @(posedge clk or posedge rst) if (rst) q2 <= 3; else q2 <= q0;
  always @(posedge ck2) b = q1;
  assign y = m[u]; endmodule
