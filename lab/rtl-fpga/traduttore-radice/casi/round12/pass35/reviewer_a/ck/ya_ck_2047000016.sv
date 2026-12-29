//C clk=2
module case_2047000016(input clk, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg g [0:3]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge clk or posedge rst) if (rst) begin g[0] <= 0; g[3] <= 0; end else begin g[0] <= en ^ d[1]; g[3] <= d[0]; end
  always_latch if (!clk) l = en;
  always_latch if (l) l2 = d[3];
  wire k = l ? clk : clk;
  always @(posedge clk) begin m[w] <= q0; if (en) m[u] <= q1; end
  always @(posedge g[0]) q0 <= q0 + 1;
  always @(negedge g[3]) q1 <= q0 ^ q2;
  always @(posedge k or posedge g[0]) if (g[0]) q2 <= 9; else q2 <= m[w];
  always @(posedge clk) b <= b + 1;
  assign y = {l,l2,k,en}; endmodule
