//C clk=2
module case_2045000045(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [3:0] g; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk) begin g[2] <= d[0]; g[w] <= en; end
  always_latch if (clk) l = b[0];
  always_latch if (g[w]) l2 = m[w][2];
  wire k = g[2];
  always @(posedge clk) begin m[w] <= q0; if (l) m[u] <= ~d; end
  always @(negedge k) q0 <= q0 + 1;
  always @(posedge clk) q1 <= b;
  always @(posedge k or negedge l) if (!l) q2 <= 0; else q2 <= q0;
  always @(posedge clk) b = b + 1;
  assign y = b ^ q0; endmodule
