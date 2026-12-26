module sv64(input clk, input [63:0] a, output [63:0] y3, output [63:0] y5, output [63:0] y7, output [63:0] y33, output [63:0] y40, output [63:0] y60, output [63:0] y63, output [63:0] y64, output [63:0] y65, output [63:0] y70, output [63:0] y100);
assign y3 = {<<3{a}};
assign y5 = {<<5{a}};
assign y7 = {<<7{a}};
assign y33 = {<<33{a}};
assign y40 = {<<40{a}};
assign y60 = {<<60{a}};
assign y63 = {<<63{a}};
assign y64 = {<<64{a}};
assign y65 = {<<65{a}};
assign y70 = {<<70{a}};
assign y100 = {<<100{a}};
endmodule
