//C clk=4,ck2=6
module case_2047000022(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg g [0:3]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk) begin g[1] = m[w][0]; g[3] = en ^ d[1]; end
  always_latch if (clk) l = b[0];
  always_latch if (!clk) l2 = l;
  wire k = ck2 & l2;
  always @(posedge clk) begin m[w] <= q0; if (l) m[u] <= q1; end
  always @(negedge k) q0 <= m[w];
  always @(posedge ck2) q1 <= q0 ^ q2;
  always @(posedge ck2 or posedge g[1]) if (g[1]) q2 <= 9; else q2 <= m[w];
  always @(posedge ck2) b <= q1;
  assign y = b ^ q0; endmodule
