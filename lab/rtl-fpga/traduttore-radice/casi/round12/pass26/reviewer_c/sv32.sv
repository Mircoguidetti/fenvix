module sv32(input clk, input [31:0] a, output [31:0] y33, output [31:0] y34, output [31:0] y63, output [31:0] y65, output [31:0] y66, output [31:0] y99, output [31:0] y129);
assign y33 = {<<33{a}};
assign y34 = {<<34{a}};
assign y63 = {<<63{a}};
assign y65 = {<<65{a}};
assign y66 = {<<66{a}};
assign y99 = {<<99{a}};
assign y129 = {<<129{a}};
endmodule
