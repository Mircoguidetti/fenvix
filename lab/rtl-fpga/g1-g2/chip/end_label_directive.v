// round 30: a directive after `endmodule : name` on the same line must be repeated after the wrapper
module ud5(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule : ud5 `unconnected_drive pull1
