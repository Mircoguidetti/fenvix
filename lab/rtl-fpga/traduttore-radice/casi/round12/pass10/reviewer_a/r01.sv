// index beyond the end only in value terms: several shapes with 3 rows
module r01(input clk, input [1:0] r, input [2:0] c, input [7:0] d, input we, output reg [71:0] t, output [7:0] q, output [7:0] q2, output reg [95:0] m, output [31:0] mq);
  always @(posedge clk) if (we && r < 3) t[r*24 + (2 - c[1:0])*8 +: 8] <= d;
  assign q = t[(2 - r)*24 + c[1:0]*8 +: 8];
  assign q2 = t[{r, c} +: 8];
  always @(posedge clk) if (r != 3) m[(2 - r)*32 +: 32] <= {4{d}};
  assign mq = m[32*(r % 3) +: 32];
endmodule
