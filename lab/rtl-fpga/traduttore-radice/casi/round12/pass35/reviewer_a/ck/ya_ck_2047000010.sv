//C clk=2,ck2=6@1
module case_2047000010(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  reg [1:0] g [0:1]; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(negedge clk or posedge rst) if (rst) begin g[0][1] = 0; g[u[0]][0] = 0; end else begin g[0][1] = en; g[u[0]][0] = en; end
  always_latch if (!g[u[0]][0]) l = g[0][1];
  always_latch if (!ck2) l2 = b[1];
  wire k = clk & l;
  always @(posedge k) begin m[w] <= d; if (d[0]) m[u] <= ~d; end
  always @(negedge k) q0 <= q1 + 1;
  always @(negedge clk) q1 <= q0 ^ q2;
  always @(posedge clk or negedge l) if (!l) q2 <= 0; else q2 <= q0;
  always @(posedge clk) b = d;
  assign y = b ^ q0; endmodule
