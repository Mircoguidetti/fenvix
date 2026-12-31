module n08 (input clk, input en, input [7:0] d, e, output reg [7:0] q);
  tri [7:0] bus; assign bus = en ? d : 8'bz; assign bus = en ? 8'bz : e;
  always @(posedge clk) q <= bus;
endmodule
