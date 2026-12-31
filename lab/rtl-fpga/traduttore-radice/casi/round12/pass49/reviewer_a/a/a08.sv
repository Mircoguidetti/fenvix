//TOP t
module t(input clk, input [1:0] s, input g, input [31:0] d, output logic [127:0] y);
  logic [127:0] l [2];
  always_latch if (!clk) l[0][{s,5'd0} +: 32] = d;
  always_latch if (!clk && g) l[1][{s,5'd0} +: 32] = ~d;
  assign y = l[0] ^ l[1];
endmodule
