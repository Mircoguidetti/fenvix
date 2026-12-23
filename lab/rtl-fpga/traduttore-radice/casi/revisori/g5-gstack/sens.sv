module q(input clk, input [3:0] a, input [3:0] b, output reg [3:0] o, output [3:0] o2);
  reg [3:0] r;
  always @(a) o = a & b;
  always @(posedge clk) r <= a;
  assign o2 = r;
endmodule
