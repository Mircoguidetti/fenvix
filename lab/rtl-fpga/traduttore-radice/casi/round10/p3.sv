module p3(input clk, input sel, input [5:0] e, output reg [5:0] q);
  always @(posedge clk iff sel) q[3:0] <= e; 
  always @(posedge clk) q[5:4] <= e;
endmodule
