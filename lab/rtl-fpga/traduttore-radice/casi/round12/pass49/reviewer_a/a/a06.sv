//TOP t
module t(input clk, input [2:0] s, input [7:0] d, output logic [63:0] y);
  logic [63:0] l;
  always_latch if (!clk) l[{s,3'd0} +: 8] = d;
  assign y = l;
endmodule
