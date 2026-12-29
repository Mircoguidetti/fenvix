//C clk=2
module case_2047000002(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk or posedge rst) if (rst) begin g[0][1] = 0; g[1][0] = 0; end else begin g[0][1] = m[w][0]; g[1][0] = en; end
  always_latch if (!clk) l = m[w][1];
  always_latch if (en) l2 = m[w][2];
  wire k = clk & l2;
  always @(negedge clk) begin m[w] <= q0; if (d[0]) m[u] <= m[w]; end
  always @(posedge g[1][0]) q0 <= q1 + 1;
  always @(posedge g[1][0] iff l) q1 <= m[u];
  always @(posedge clk or negedge l) if (!l) q2 <= 0; else q2 <= b;
  always @(posedge clk) b = d;
  assign y = m[u]; endmodule
