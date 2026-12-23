module q(input clk, input en, input [3:0] a, output [3:0] o, output reg [3:0] z);
  reg [3:0] l;
  always @* if (en) l = a;
  always @(posedge clk) z <= l;
  assign o = l;
endmodule
