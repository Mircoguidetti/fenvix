module q(input clk, input a, input b, input [3:0] x, output [3:0] o0);
  reg [3:0] h = 4'd6;
  always @(posedge clk) if (a) h[1:0] <= x[1:0];
  always @(negedge clk) if (b) h[3:2] <= x[1:0];
  assign o0 = h;
endmodule
