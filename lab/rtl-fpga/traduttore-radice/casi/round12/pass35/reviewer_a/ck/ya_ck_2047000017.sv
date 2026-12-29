//C clk=2,ck2=2
module case_2047000017(input clk, input ck2, input rst, input en, input [1:0] w, u, input [3:0] d, output reg [3:0] q0, q1, q2, output [3:0] y);
  struct packed {logic x; logic [2:0] y;} g; reg [3:0] m [0:3]; reg l, l2; reg [3:0] b;
  always @(posedge ck2 or posedge rst) if (rst) begin g.y[1] = 0; g.x = 0; end else begin g.y[1] = en; g.x = ~g.x; end
  always_latch if (!g.x) l = d[2];
  always_latch if (!ck2) l2 = d[3];
  wire k = clk | l2;
  always @(posedge k) begin m[w] <= b; if (d[0]) m[u] <= m[w]; end
  always @(posedge k) q0 <= m[w];
  always @(posedge ck2 iff g.y[1]) q1 <= q0 ^ q2;
  always @(posedge k or negedge l) if (!l) q2 <= 0; else q2 <= q0;
  always @(posedge ck2) b = m[u];
  assign y = b ^ q0; endmodule
