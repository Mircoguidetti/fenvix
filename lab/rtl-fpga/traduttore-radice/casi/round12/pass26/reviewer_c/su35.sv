module su35(input clk, input [34:0] a, output [34:0] y36, output [34:0] y40, output [34:0] y48, output [34:0] y63, output [34:0] y64, output [34:0] y65, output [34:0] y100, output [34:0] y128, output [34:0] y300);
assign y36 = {<<36{a}};
assign y40 = {<<40{a}};
assign y48 = {<<48{a}};
assign y63 = {<<63{a}};
assign y64 = {<<64{a}};
assign y65 = {<<65{a}};
assign y100 = {<<100{a}};
assign y128 = {<<128{a}};
assign y300 = {<<300{a}};
endmodule
