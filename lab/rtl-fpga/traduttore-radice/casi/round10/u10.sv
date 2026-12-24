module cg(input c, input e, input t, output g); reg l; always_latch if (!c) l = e | t; assign g = c & l; endmodule
module u10 #(parameter EN = 0)(input clk, input clk2, input en, input [5:0] d, output reg [5:0] q, output reg [5:0] r);
  always @(posedge clk) r <= d;
  wire g; cg i(.c(clk2), .e(EN[0] & en), .t(1'b0), .g(g));
  always @(posedge g) q <= d;
endmodule
