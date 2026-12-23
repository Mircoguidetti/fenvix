module q(input clk, input we, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] mm [0:15]; reg [3:0] z = 4'd0;
  always @(posedge clk) if (we) mm[x] <= 4'd5;
  always @(posedge clk) z <= x;
  assign o0 = mm[x]; assign o1 = z;
endmodule
