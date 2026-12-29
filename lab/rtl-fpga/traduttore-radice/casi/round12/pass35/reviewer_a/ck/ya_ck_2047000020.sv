//C clk=4,ck2=6
module case_2047000020(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge ck2) begin g[0][1] <= en ^ d[1]; g[1][0] <= en; end
  always_latch if (clk) l = g[0][1];
  always_latch if (!clk) l2 = en;
  wire k = ck2 & g[0][1];
  always @(posedge clk) begin m[w] <= d; if (l) m[u] <= q1; end
  always @(posedge k) q0 <= b;
  always @(posedge ck2) q1 <= d;
  always @(posedge ck2 or negedge l) if (!l) q2 <= 0; else q2 <= m[w];
  always @(posedge ck2) b = q1;
  assign y = b ^ q0; endmodule
