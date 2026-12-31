//C clk=2
module ic_ex12(input clk, input [30:0] a0, input [64:0] a1, input [15:0] a2, input [15:0] a3, output [1:0] ow5, output [32:0] ow6, output [4:0] ow7, output [31:0] ow9, output [69:0] ow11, output [0:0] ow12);
  logic [15:0] w0; always_ff @(posedge clk) w0 <= 16'(((!a1[50] & (a3[5] ? !a2[4] : (a2[2] != a2[6]))) != (a3[5] | ((a0[22] ? !a1[41] : a1[13]) & (a3[12] ^ !a2[5])))));
  logic signed [32:0] w1; always_comb begin w1 = 33'(a2); if (((&a3[5:4]) & (a3[9:5] > 5'(a2 >> 0)))) w1 = ({31'((a2) >>> 3), ~2'd2} & (33'(a2) / 33'd13)); end
  logic signed [31:0] w2; assign w2 = {(((a3[9:9] - a0[2:2]) / 1'd1) / 1'd1), {(~{w0[14:5], 1'(a2 >> 0)}), ({20{a0[14]}} | 20'($unsigned(w1) - 1))}};
  logic signed [31:0] w3; assign w3 = (({a2[7:1], (25'd24917366 >> w1[22:21])} / 32'd30) | ((~w1[10] ^ !a3[1]) ? ({32{(29'(w1 >> 4) != 29'(w0))}} | (32'(a2) << a3[10:9])) : {32{((((~&w2[29:28]) != (!a1[13] ^ a0[24])) ~^ ((w2[26:12] >= 15'(a1 >> 23)) != a3[2])) == ((~w0[7] != w0[8]) & ((&w1[21:15]) & a2[2])))}}));
  logic signed [4:0] w4; always_comb begin w4 = ((((a2[13:9] & 5'(a0 >> 14)) + a3[11:7]) >>> 7'(a2 >> 9)) << 6); if ((^a2[7:2])) w4 = 5'($unsigned(a1) * 3); end
  logic signed [1:0] w5; always_comb begin w5 = a3[6:5]; if (w3[4]) w5 = {2{(|w4[3:0])}}; end
  logic [32:0] w6; always_comb begin w6 = {(((29'(a3) ^ w3[31:3]) % 29'd47) & (29'((~w1[9] || (a1[26] ? (a2[0] ? (~|a2[11:8]) : ~w2[25]) : ~a2[6]))) >>> 22)), 4'(w4 >> 0)}; if (~w0[8]) w6 = (33'd0 | (~((33'(a0) >>> 5'(w0 >> 9)) << 21))); end
  logic signed [4:0] w7; assign w7 = 5'((w5[0:0] != ~1'd0));
  logic [0:0] w8; always_ff @(posedge clk) w8 <= (((~^w3[23:3]) ? (30'(a0 >> 1) != a0[29:0]) : ((a0[14] ~^ a2[13]) ? (a0[11] & !w2[24]) : (w7[4:0] == w3[28:24]))) ? (&2'(a3 >> 12)) : (((w3[2] ? !a0[23] : ~w2[21]) ^ (w5[0] ^ a0[14])) || (w4[0] | (a2[1] | a0[21]))));
  logic [31:0] w9; assign w9 = (-(((~{15'h26b4, 17'(w0)}) << 3)));
  logic [0:0] w10; always_comb begin w10 = ((((|a2[11:0]) ^ ~w0[2]) ^ a3[13]) ? a2[4] : (w4[3] && w1[13])); if ((~w5[1] & w6[31])) w10 = w9[20:20]; end
  logic [69:0] w11; always_ff @(posedge clk) w11 <= (-((70'(w0) + 70'(w6))));
  logic [0:0] w12; always_ff @(posedge clk) w12 <= !w10[0];
  assign ow5 = w5, ow6 = w6, ow7 = w7, ow9 = w9, ow11 = w11, ow12 = w12;
endmodule
