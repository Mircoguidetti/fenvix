// fall none data clk2 =
module case_10412057(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge clk2) if (s) y = w + y;
  
  reg s = 0; reg [3:0] w = 0; always @(negedge clk) begin s = d[0] & sel; w = w ^ e; end
  assign o = y; assign p = {z, s, w, 1'b0};
endmodule
