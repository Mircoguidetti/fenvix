module sv8(input clk, input [7:0] a, output [7:0] y1, output [7:0] y2, output [7:0] y3, output [7:0] y4, output [7:0] y5, output [7:0] y6, output [7:0] y7);
assign y1 = {<<1{a}};
assign y2 = {<<2{a}};
assign y3 = {<<3{a}};
assign y4 = {<<4{a}};
assign y5 = {<<5{a}};
assign y6 = {<<6{a}};
assign y7 = {<<7{a}};
endmodule
