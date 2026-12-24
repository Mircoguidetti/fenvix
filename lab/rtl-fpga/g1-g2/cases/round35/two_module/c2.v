module step(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + d + 8'd6;
endmodule
module c2(input clk, input [7:0] d, output [7:0] q);
  step s(.clk(clk), .d(d), .q(q));
endmodule
