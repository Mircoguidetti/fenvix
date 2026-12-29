//C clk=2,ck2=2
module case_2047000012(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(negedge clk or posedge rst) if (rst) begin g[1][0] <= 0; g[0][1] <= 0; end else begin g[1][0] <= q0[0]; g[0][1] <= ~g[0][1]; end
  always_latch if (clk) l = en;
  always_latch if (!clk) l2 = en;
  wire k = ck2 & g[1][0];
  always @(posedge ck2) begin m[w] <= d; if (l) m[u] <= ~d; end
  always @(negedge g[1][0]) q0 <= b;
  always @(posedge ck2 iff m[u][3]) q1 <= q0 ^ q2;
  always @(posedge ck2) q2 <= m[w];
  always @(posedge clk) b <= d;
  assign y = b ^ q0; endmodule
