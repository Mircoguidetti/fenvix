//TOP t
// always_ff with latch and few lanes in an array, partial past end in 64-bit elements
module t(input clk, input [2:0] s, input g, input [7:0] d, output logic [63:0] y, y2);
  logic [59:0] m [2];
  logic [59:0] l [2];
  always_ff @(posedge clk) m[g][{s,3'd0} +: 8] <= d;
  always_latch if (!clk) l[g][{s,3'd0} +: 8] = d;
  assign y = 64'(m[0]) ^ 64'(l[1]); assign y2 = 64'(m[1]) ^ 64'(l[0]);
endmodule
