//TOP t
module t(input clk, input [2:0] s, input g, input [7:0] d, output logic [63:0] y);
  logic [63:0] l [2];
  always_latch if (!clk) l[g][{s,3'd0} +: 8] = d;
  assign y = l[0] ^ l[1];
endmodule
