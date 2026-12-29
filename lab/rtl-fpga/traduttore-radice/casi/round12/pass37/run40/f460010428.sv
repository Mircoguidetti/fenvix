//C clk=2,ck2=6@1
module case_460010428(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [3:0] g; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(negedge clk or posedge rst) if (rst) begin g[2] = 0; g[0] = 0; end else begin g[2] = d[0]; g[0] = en; end
  always_latch if (clk) l = m[w][1];
  always_latch if (g[0]) l2 = b[1];
  wire k = clk | l2;
  always @(negedge ck2) begin m[w] <= q0; if (en) m[u] <= q1; end
  always @(negedge k iff g[2]) q0 <= d;
  always @(posedge k iff g[2]) q1 <= d;
  always @(posedge k or posedge rst) if (rst) q2 <= 3; else q2 <= b;
  always @(posedge ck2) b <= m[u];
  assign y = m[u]; endmodule
