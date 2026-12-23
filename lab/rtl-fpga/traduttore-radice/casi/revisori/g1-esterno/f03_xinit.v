module q(input clk, input we, input [3:0] a, output [3:0] o);
  reg [3:0] h = 4'b1x01;
  always @(posedge clk) if (we) h <= a;
  assign o = h;
endmodule
