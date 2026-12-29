//C clk=2
module case_460010570(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  struct packed {logic x; logic [2:0] y;} g; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(negedge clk) begin g.y[1] = en; g.x = en ^ d[1]; end
  always_latch if (!g.x) l = ^q1;
  always_latch if (!clk) l2 = m[w][2];
  wire k = l ? clk : clk;
  always @(posedge clk) begin m[w] <= m[u] + d; if (l) m[u] <= m[w]; end
  always @(negedge g.x) q0 <= q1 + 1;
  always @(posedge g.x iff g.y[1]) q1 <= d;
  always @(posedge clk or negedge l) if (!l) q2 <= 0; else q2 <= q2 + d;
  always @(posedge clk) b <= b + 1;
  assign y = {l,l2,k,en}; endmodule
