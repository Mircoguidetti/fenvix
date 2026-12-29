//C clk=2,ck2=6@1
module case_2047000006(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [3:0] g; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(negedge clk) begin g[0] <= d[0]; g[2] <= en; end
  always_latch if (!clk) l = d[2];
  always_latch if (!clk) l2 = l;
  wire k = clk | l2;
  always @(posedge k) begin m[w] <= b; if (l) m[u] <= q1; end
  always @(posedge g[0]) q0 <= q0 + 1;
  always @(negedge ck2) q1 <= q1 + d;
  always @(posedge k or posedge rst) if (rst) q2 <= 3; else q2 <= m[w];
  always @(posedge clk) b <= b + 1;
  assign y = m[u]; endmodule
