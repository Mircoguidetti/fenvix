`begin_keywords "1364-2005"
module s(input clk, input [3:0] x, output [3:0] y); reg [3:0] logic; always @(posedge clk) logic <= x; assign y = logic; endmodule
`end_keywords
