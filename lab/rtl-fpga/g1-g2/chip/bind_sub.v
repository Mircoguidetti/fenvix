// round 30: a chip with a sub-module that a bench bind goes into
module inc8(input clk, input [7:0] a, output reg [7:0] y);
  reg [7:0] seen = 8'h00;
  initial y = 8'h00;
  always @(posedge clk) begin y <= a + 8'd1; seen <= a; end
endmodule
module bs(input clk, input [7:0] d, output [7:0] q);
  inc8 u_inc(.clk(clk), .a(d), .y(q));
endmodule
