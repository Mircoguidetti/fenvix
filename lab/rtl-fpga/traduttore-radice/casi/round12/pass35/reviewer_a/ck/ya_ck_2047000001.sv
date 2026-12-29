//C clk=2,ck2=6@1
module case_2047000001(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge ck2 or posedge rst) if (rst) begin g[0][1] <= 0; g[1][0] <= 0; end else begin g[0][1] <= d[0]; g[1][0] <= m[w][0]; end
  always_latch if (!g[1][0]) l = d[2];
  always_latch if (l) l2 = b[1];
  wire k = l ? clk : ck2;
  always @(posedge k) begin m[w] <= d; if (l) m[u] <= q1; end
  always @(negedge g[0][1]) q0 <= b;
  always @(posedge clk) q1 <= b;
  always @(posedge ck2) q2 <= q0;
  always @(posedge ck2) b = d;
  assign y = b ^ q0; endmodule
