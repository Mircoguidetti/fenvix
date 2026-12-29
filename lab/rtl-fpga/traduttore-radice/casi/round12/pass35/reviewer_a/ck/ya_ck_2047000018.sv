//C clk=4,ck2=6
module case_2047000018(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  struct packed {logic x; logic [2:0] y;} g; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(negedge clk) begin g.y[w] <= ~g.y[w]; g.x <= en; end
  always_latch if (clk) l = ^q1;
  always_latch if (en) l2 = d[3];
  wire k = ck2 & l2;
  always @(posedge clk) begin m[w] <= d; if (en) m[u] <= ~d; end
  always @(posedge k iff m[u][3]) q0 <= m[w];
  always @(negedge g.x) q1 <= q1 + d;
  always @(posedge clk or negedge l) if (!l) q2 <= 0; else q2 <= m[w];
  always @(posedge ck2) b <= m[u];
  assign y = {l,l2,k,en}; endmodule
