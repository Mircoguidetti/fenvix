module p2(input clk, input rst_n, input sel, input [5:0] e, output reg [5:0] q);
  always @(posedge clk iff sel) q[3:0] <= e; 
  always @(posedge clk or negedge rst_n) if (!rst_n) q[5:4] <= 0; else q[5:4] <= e;
endmodule
