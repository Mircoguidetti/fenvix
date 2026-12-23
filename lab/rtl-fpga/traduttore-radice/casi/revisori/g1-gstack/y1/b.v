module q(input clk, input a, input b, input [3:0] x, output [3:0] o0);
  reg [3:0] h = 4'd6;
  always @(posedge clk) if (a) h[2:0] <= x[2:0];
  always @(posedge clk) if (b) h[3:1] <= x[3:1];
  assign o0 = h;
endmodule
