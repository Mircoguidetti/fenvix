module q(input clk, input we, input [3:0] i, input [3:0] a, output [3:0] o);
  reg [3:0] m [0:15]; initial begin m[0] = 4'd5; m[1] = 4'd7; end
  always @(posedge clk) if (we) m[i] <= a;
  assign o = m[i];
endmodule
