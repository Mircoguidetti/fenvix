module tie(input clk, input [7:0] d, output ready, output [7:0] id, output reg [7:0] q);
  assign ready = 1'b1;
  assign id = 8'h42;
  initial q = 0;
  always @(posedge clk) q <= q + d;
endmodule
