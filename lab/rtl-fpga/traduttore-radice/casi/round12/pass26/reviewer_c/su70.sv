module su70(input clk, input [69:0] a, output [69:0] y71, output [69:0] y80, output [69:0] y100, output [69:0] y128, output [69:0] y129, output [69:0] y256, output [69:0] y300);
assign y71 = {<<71{a}};
assign y80 = {<<80{a}};
assign y100 = {<<100{a}};
assign y128 = {<<128{a}};
assign y129 = {<<129{a}};
assign y256 = {<<256{a}};
assign y300 = {<<300{a}};
endmodule
