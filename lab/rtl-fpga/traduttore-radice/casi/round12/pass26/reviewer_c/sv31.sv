module sv31(input clk, input [30:0] a, output [30:0] y32, output [30:0] y33, output [30:0] y34, output [30:0] y35);
assign y32 = {<<32{a}};
assign y33 = {<<33{a}};
assign y34 = {<<34{a}};
assign y35 = {<<35{a}};
endmodule
