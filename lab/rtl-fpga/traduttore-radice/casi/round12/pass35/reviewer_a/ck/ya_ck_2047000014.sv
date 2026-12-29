//C clk=2,ck2=6@1
module case_2047000014(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [3:0] g; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge ck2) begin g[w] <= d[0]; g[2] <= en; end
  always_latch if (g[w]) l = en;
  always_latch if (g[2]) l2 = m[w][2];
  wire k = clk | l2;
  always @(negedge ck2) begin m[w] <= m[u] + d; if (d[0]) m[u] <= q1; end
  always @(posedge g[2]) q0 <= q1 + 1;
  always @(posedge clk) q1 <= d;
  always @(posedge ck2 or negedge l) if (!l) q2 <= 0; else q2 <= m[w];
  always @(posedge ck2) b <= b + 1;
  assign y = {l,l2,k,en}; endmodule
