module oa4(input clk, input [2:0] sel, input [7:0] a, b, c, input en, output reg [7:0] q, output [7:0] bus);
 wire [7:0] ibus; assign ibus = (sel == 0) ? a : 8'bz; assign ibus = (sel == 1) ? b : 8'bz; assign ibus = (sel > 1) ? c : 8'bz; assign bus = ibus; reg gate; wire gclk; always @(clk or en) if (!clk) gate <= en; assign gclk = clk & gate; always @(posedge gclk) q <= ibus + 1;
endmodule
