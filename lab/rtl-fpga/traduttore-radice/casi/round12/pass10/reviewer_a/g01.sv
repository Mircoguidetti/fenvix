// width of the carry through intermediate names, functions, ternaries, ports of a child module
module sub65(input [63:0] a, b, output [64:0] s, output neg); assign s = a - b; assign neg = s[64]; endmodule
module g01(input clk, input [63:0] a, b, input c, input [7:0] d, output reg [7:0] y, output o1, output o2, output reg [2:0] f, output [64:0] sm);
  wire [64:0] s; wire neg; sub65 u(.a, .b, .s, .neg);
  assign o1 = neg ? c : ~c;
  assign o2 = (neg | c) & (s[63:0] != 0);
  always @(posedge clk) if (neg ^ c) y <= d + {7'b0, neg};
  always @(posedge clk) f <= {neg, c, neg & c} + f;
  assign sm = (c ? s : ~s) + {64'b0, neg};
endmodule
