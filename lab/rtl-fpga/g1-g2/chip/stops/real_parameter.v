module rp #(parameter real R = 1.5) (input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'd0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
