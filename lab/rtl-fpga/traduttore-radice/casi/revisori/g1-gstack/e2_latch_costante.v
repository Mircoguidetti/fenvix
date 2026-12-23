module q(input clk, input en, input [3:0] x, output [3:0] o0, output reg [3:0] o1);
  reg [3:0] l;
  always @* if (en) l = 4'd5;
  always @(posedge clk) o1 <= l + x;
  assign o0 = l;
endmodule
