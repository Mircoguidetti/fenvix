module sv60(input clk, input [59:0] a, output [59:0] y65, output [59:0] y66, output [59:0] y70, output [59:0] y96, output [59:0] y97, output [59:0] y129);
assign y65 = {<<65{a}};
assign y66 = {<<66{a}};
assign y70 = {<<70{a}};
assign y96 = {<<96{a}};
assign y97 = {<<97{a}};
assign y129 = {<<129{a}};
endmodule
