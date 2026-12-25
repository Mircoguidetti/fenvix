module gck(input clk, input en, output co, output gc, output reg [3:0] q);
  assign co = clk; assign gc = clk & en;
  always @(posedge clk) q <= q + en;
endmodule
