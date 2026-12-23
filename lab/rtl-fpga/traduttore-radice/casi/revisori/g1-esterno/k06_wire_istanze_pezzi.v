module s(input clk, input [3:0] a, output reg [3:0] o); always @(posedge clk) o <= a; endmodule
module q(input clk, input [7:0] a, output [7:0] o);
  s u0(clk, a[3:0], o[3:0]); s u1(clk, a[7:4], o[7:4]);
endmodule
