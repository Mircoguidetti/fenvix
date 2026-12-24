// reset none data clk2 =
module case_10403921(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk or negedge rst_n) if (!rst_n) begin s = 1; w = 11; end else begin s = ~s; w = d; end
  always @(posedge clk2) if (s) y = w + y;
  
  assign o = y; assign p = {z, s, w, 1'b0};
endmodule
