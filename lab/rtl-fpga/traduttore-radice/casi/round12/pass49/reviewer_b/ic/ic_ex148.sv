//C clk=2
module ic_ex148(input clk, input [30:0] a0, input [64:0] a1, input [62:0] a2, input [7:0] a3, output [32:0] ow3, output [99:0] ow4, output [15:0] ow8);
  logic [15:0] w0; always_comb begin w0 = ((({5'(a1 >> 60), a1[53:43]} | a1[61:46]) >> 2) | (-(16'(a3)))); if (~a3[2]) w0 = (16'($signed(a0) + 3) | ({(-(10'd0)), (a3[0] ? a3[5:0] : 6'd10)} >> a0[15:11])); end
  logic [32:0] w1; assign w1 = ((33'(a0) & (33'd1 + (a1[40:8] + 33'(w0)))) ^ (a1[42:10] >>> 25));
  logic signed [69:0] w2; always_comb begin w2 = ((a1[62:58] <= {5{1'b1}}) ? {a3[4:0], ((65'd0 ^ a1[64:0]) | (~65'(w0)))} : 70'(a1)); if (~a1[54]) w2 = ({70{w0[15]}} & 70'(a2)); end
  logic [32:0] w3; always_ff @(posedge clk) w3 <= 33'((w1[8] & ((!a0[26] == (a2[43] && ~w1[4])) ~^ ((a3[3] && a1[47]) && (w1[10] & w2[62])))));
  logic [99:0] w4; assign w4 = {(85'($signed(a2) + 42) << w1[13:7]), (~((a2[32:18] | 15'(w3 >> 9)) % 15'd74))};
  logic [69:0] w5; always_comb begin w5 = {22'($unsigned(w0) - 1), {~37'd1, 11'($unsigned(w3) * 5)}}; if ((((a2[49:15] > 35'(w0)) & ((w2[1] == ~w0[13]) & ~a3[7])) != w2[52])) w5 = (70'(a3) | 70'(a0)); end
  logic signed [63:0] w6; assign w6 = 64'((w5[11] | w5[21]));
  logic [39:0] w7; assign w7 = {(~{(~w3[20:11]), (a2[37:34] >> 2)}), (w1[28:3] << 2'(a0 >> 6))};
  logic [15:0] w8; always_comb begin w8 = ((~16'((w2) + 3)) ^ {w2[50:49], (w7[22:9] | (14'd0 | 14'(a1 >> 23)))}); if (!a0[9]) w8 = {1'd1, (((w6[19] ? w6[51:37] : a2[28:14]) << 16) - ((w7[33:19] << w0[6:5]) | (w6[56:42] - w4[84:70])))}; end
  assign ow3 = w3, ow4 = w4, ow8 = w8;
endmodule
