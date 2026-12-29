//C clk=2
module case_2047000015(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg g [0:3]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(negedge clk) begin g[3] = m[w][0]; g[0] = d[0]; end
  always_latch if (!clk) l = m[w][1];
  always_latch if (g[0]) l2 = g[3];
  wire k = g[3];
  always @(negedge clk) begin m[w] <= m[u] + d; if (d[0]) m[u] <= q1; end
  always @(negedge k iff m[u][3]) q0 <= q1 + 1;
  always @(posedge g[0] iff g[3]) q1 <= d;
  always @(posedge clk or posedge g[3]) if (g[3]) q2 <= 9; else q2 <= b;
  always @(posedge clk) b = b + 1;
  assign y = m[u]; endmodule
