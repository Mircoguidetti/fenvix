module s(input [7:0] x, output [7:0] y); assign y = x; endmodule
module t(input clk, input [2:0] a, output [7:0] q, output [7:0] r, output reg [7:0] w);
assign q = {<<{a}}; assign r = 8'({<<{a}}) | 8'd0; always @(posedge clk) w <= 8'({<<{a}});
endmodule
