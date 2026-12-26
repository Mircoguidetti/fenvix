module p0(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] < v0[m]; endmodule // < 0
module q0(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x < v0[m]; endmodule // < 0
module p1(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] < v1[4 +: 2]; endmodule // < 1
module q1(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] < 2'b0x; endmodule // < 1
module p2(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] < (a&b); endmodule // < 2
module q2(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x < (a&b); endmodule // < 2
module p3(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] < v0[1:0]; endmodule // < 3
module q3(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x < v0[1:0]; endmodule // < 3
module p4(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] <= v0[m]; endmodule // <= 0
module q4(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x <= v0[m]; endmodule // <= 0
module p5(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] <= v1[4 +: 2]; endmodule // <= 1
module q5(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] <= 2'b0x; endmodule // <= 1
module p6(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] <= (a&b); endmodule // <= 2
module q6(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x <= (a&b); endmodule // <= 2
module p7(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] <= v0[1:0]; endmodule // <= 3
module q7(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x <= v0[1:0]; endmodule // <= 3
module p8(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] > v0[m]; endmodule // > 0
module q8(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x > v0[m]; endmodule // > 0
module p9(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] > v1[4 +: 2]; endmodule // > 1
module q9(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] > 2'b0x; endmodule // > 1
module p10(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] > (a&b); endmodule // > 2
module q10(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x > (a&b); endmodule // > 2
module p11(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] > v0[1:0]; endmodule // > 3
module q11(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x > v0[1:0]; endmodule // > 3
module p12(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] >= v0[m]; endmodule // >= 0
module q12(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x >= v0[m]; endmodule // >= 0
module p13(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] >= v1[4 +: 2]; endmodule // >= 1
module q13(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] >= 2'b0x; endmodule // >= 1
module p14(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] >= (a&b); endmodule // >= 2
module q14(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x >= (a&b); endmodule // >= 2
module p15(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] >= v0[1:0]; endmodule // >= 3
module q15(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x >= v0[1:0]; endmodule // >= 3
module p16(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] == v0[m]; endmodule // == 0
module q16(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x == v0[m]; endmodule // == 0
module p17(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] == v1[4 +: 2]; endmodule // == 1
module q17(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] == 2'b0x; endmodule // == 1
module p18(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] == (a&b); endmodule // == 2
module q18(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x == (a&b); endmodule // == 2
module p19(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] == v0[1:0]; endmodule // == 3
module q19(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x == v0[1:0]; endmodule // == 3
module p20(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] != v0[m]; endmodule // != 0
module q20(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x != v0[m]; endmodule // != 0
module p21(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] != v1[4 +: 2]; endmodule // != 1
module q21(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] != 2'b0x; endmodule // != 1
module p22(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] != (a&b); endmodule // != 2
module q22(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x != (a&b); endmodule // != 2
module p23(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] != v0[1:0]; endmodule // != 3
module q23(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x != v0[1:0]; endmodule // != 3
module p24(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] + v0[m]; endmodule // + 0
module q24(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x + v0[m]; endmodule // + 0
module p25(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] + v1[4 +: 2]; endmodule // + 1
module q25(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] + 2'b0x; endmodule // + 1
module p26(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] + (a&b); endmodule // + 2
module q26(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x + (a&b); endmodule // + 2
module p27(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] + v0[1:0]; endmodule // + 3
module q27(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x + v0[1:0]; endmodule // + 3
module p28(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] - v0[m]; endmodule // - 0
module q28(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x - v0[m]; endmodule // - 0
module p29(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] - v1[4 +: 2]; endmodule // - 1
module q29(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] - 2'b0x; endmodule // - 1
module p30(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] - (a&b); endmodule // - 2
module q30(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x - (a&b); endmodule // - 2
module p31(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] - v0[1:0]; endmodule // - 3
module q31(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x - v0[1:0]; endmodule // - 3
module p32(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] & v0[m]; endmodule // & 0
module q32(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x & v0[m]; endmodule // & 0
module p33(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] & v1[4 +: 2]; endmodule // & 1
module q33(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] & 2'b0x; endmodule // & 1
module p34(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] & (a&b); endmodule // & 2
module q34(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x & (a&b); endmodule // & 2
module p35(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] & v0[1:0]; endmodule // & 3
module q35(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x & v0[1:0]; endmodule // & 3
module p36(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] | v0[m]; endmodule // | 0
module q36(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x | v0[m]; endmodule // | 0
module p37(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] | v1[4 +: 2]; endmodule // | 1
module q37(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] | 2'b0x; endmodule // | 1
module p38(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] | (a&b); endmodule // | 2
module q38(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x | (a&b); endmodule // | 2
module p39(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] | v0[1:0]; endmodule // | 3
module q39(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x | v0[1:0]; endmodule // | 3
module p40(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] ^ v0[m]; endmodule // ^ 0
module q40(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x ^ v0[m]; endmodule // ^ 0
module p41(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] ^ v1[4 +: 2]; endmodule // ^ 1
module q41(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] ^ 2'b0x; endmodule // ^ 1
module p42(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] ^ (a&b); endmodule // ^ 2
module q42(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x ^ (a&b); endmodule // ^ 2
module p43(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] ^ v0[1:0]; endmodule // ^ 3
module q43(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x ^ v0[1:0]; endmodule // ^ 3
module p44(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] * v0[m]; endmodule // * 0
module q44(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x * v0[m]; endmodule // * 0
module p45(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] * v1[4 +: 2]; endmodule // * 1
module q45(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] * 2'b0x; endmodule // * 1
module p46(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] * (a&b); endmodule // * 2
module q46(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x * (a&b); endmodule // * 2
module p47(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] * v0[1:0]; endmodule // * 3
module q47(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x * v0[1:0]; endmodule // * 3
module p48(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] && v0[m]; endmodule // && 0
module q48(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x && v0[m]; endmodule // && 0
module p49(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] && v1[4 +: 2]; endmodule // && 1
module q49(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] && 2'b0x; endmodule // && 1
module p50(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] && (a&b); endmodule // && 2
module q50(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x && (a&b); endmodule // && 2
module p51(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] && v0[1:0]; endmodule // && 3
module q51(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x && v0[1:0]; endmodule // && 3
module p52(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] || v0[m]; endmodule // || 0
module q52(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x || v0[m]; endmodule // || 0
module p53(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] || v1[4 +: 2]; endmodule // || 1
module q53(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v0[m] || 2'b0x; endmodule // || 1
module p54(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] || (a&b); endmodule // || 2
module q54(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x || (a&b); endmodule // || 2
module p55(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = v1[4 +: 2] || v0[1:0]; endmodule // || 3
module q55(input clk, a, b, input [4:0] v0, input [2:0] m, output [7:0] o); wire [2:4] v1; assign v1 = 65'd91; assign o = 2'b0x || v0[1:0]; endmodule // || 3
