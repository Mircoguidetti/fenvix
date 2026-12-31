//C clk=2
module ic_ex10(input clk, input signed [32:0] a0, input [63:0] a1, input [127:0] a2, input [6:0] a3, output [69:0] ow0, output [32:0] ow2, output [69:0] ow3, output [4:0] ow4, output [63:0] ow6, output [7:0] ow11, output [63:0] ow12, output [4:0] ow13);
  logic [69:0] w0; always_ff @(posedge clk) w0 <= (70'(a0) % 70'd86);
  logic [39:0] w1; always_ff @(posedge clk) w1 <= w0[55:16];
  logic [32:0] w2; always_ff @(posedge clk) w2 <= 33'd0;
  logic [69:0] w3; always_comb begin w3 = 70'($unsigned(a2) + 1); if ((a3[5:0] <= ~6'd0)) w3 = (w1[34] ? 70'($signed(w0) - 35) : 70'(w2)); end
  logic [4:0] w4; assign w4 = 5'(a1[47]);
  logic [32:0] w5; assign w5 = ((w3[56:24] & (w1[1] ? (a1[46:14] >>> 22) : {33{((a0[27:7] != 21'd374208) & ((^w2[14:14]) | w2[26]))}})) | (w0[23] ? 33'(a3) : ((~w0[41:9]) | (33'(a2 >> 67) | 33'(w4)))));
  logic [63:0] w6; assign w6 = ((~w3[60] ? ((~w0[66:3]) >> 23) : (~64'hb05c7f1d09ba00f)) - ((w1[33] ? (64'hbe97c9d05a1e970e + 64'(a3)) : (!w3[22] ? 64'(w2) : 64'(w5))) | (64'(w4) << a3[6:0])));
  logic [63:0] w7; always_comb begin w7 = (~(-(64'(a0)))); if (((w0[32] | (a2[64] ? !w0[10] : (w6[10] ^ !w4[0]))) | (w3[8:5] != a3[6:3]))) w7 = (w3[67:4] | (((w3[26] & (!a3[4] & (&4'(w1 >> 15)))) ? (w0[64:1] >> 44) : ((!a2[25] == (((6'(w5 >> 4) <= 6'(w1 >> 19)) ^ (a1[39] ^ w4[2])) | ((w4[2] ? a1[35] : ~w1[18]) && (~w3[59] && w2[17])))) ? 64'(a2 >> 1) : 64'(w1))) << 0)); end
  logic signed [4:0] w8; always_comb begin w8 = {5{w1[32]}}; if ((~^w7[44:43])) w8 = (w6[14:10] >>> 1); end
  logic [7:0] w9; always_comb begin w9 = 8'd204; if (!w8[4]) w9 = (w6[22:15] >> w5[17:16]); end
  logic [0:0] w10; always_comb begin w10 = ((|w1[7:0]) & w7[0]); if (((~&a0[15:12]) && (~|w6[56:56]))) w10 = (-(1'((w6[37:35] != 3'h5)))); end
  logic [7:0] w11; assign w11 = ({{6{!w6[63]}}, 2'(w0 >> 3)} | 8'(((8'(w0 >> 12) >= w0[46:39]) ^ !w5[9])));
  logic signed [63:0] w12; always_comb begin w12 = ({33'(w11), ({27'(w9), 4'(w5 >> 18)} & 31'h3b1746c8)} << 2'(w10)); if ((~a3[3] ~^ ~w1[7])) w12 = 64'(w10); end
  logic signed [4:0] w13; always_comb begin w13 = a0[16:12]; if ((!a1[17] ~^ (w6[22:20] == 3'd0))) w13 = w7[15:11]; end
  assign ow0 = w0, ow2 = w2, ow3 = w3, ow4 = w4, ow6 = w6, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
