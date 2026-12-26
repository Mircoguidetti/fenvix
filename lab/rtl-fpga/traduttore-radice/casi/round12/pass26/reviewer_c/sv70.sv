module sv70(input clk, input [69:0] a, output [69:0] y3, output [69:0] y33, output [69:0] y40, output [69:0] y63, output [69:0] y64, output [69:0] y65, output [69:0] y69);
assign y3 = {<<3{a}};
assign y33 = {<<33{a}};
assign y40 = {<<40{a}};
assign y63 = {<<63{a}};
assign y64 = {<<64{a}};
assign y65 = {<<65{a}};
assign y69 = {<<69{a}};
endmodule
