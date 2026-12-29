//C clk=2,ck2=10@3
module case_2047000004(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg g [0:3]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk or posedge rst) if (rst) begin g[0] <= 0; g[3] <= 0; end else begin g[0] <= m[w][0]; g[3] <= ~g[3]; end
  always_latch if (!g[3]) l = en;
  always_latch if (en) l2 = m[w][2];
  wire k = l ? clk : ck2;
  always @(negedge k) begin m[w] <= q0; if (en) m[u] <= m[w]; end
  always @(posedge k) q0 <= b;
  always @(negedge ck2 iff m[u][3]) q1 <= d;
  always @(posedge ck2 or negedge l) if (!l) q2 <= 0; else q2 <= m[w];
  always @(posedge ck2) b = d;
  assign y = m[u]; endmodule
