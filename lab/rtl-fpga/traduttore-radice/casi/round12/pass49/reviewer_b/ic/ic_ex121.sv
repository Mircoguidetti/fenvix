//C clk=2
module ic_ex121(input clk, input [32:0] a0, input [62:0] a1, input [64:0] a2, input [127:0] a3, output [1:0] ow2, output [1:0] ow4, output [99:0] ow5, output [1:0] ow7);
  logic signed [63:0] w0; always_ff @(posedge clk) w0 <= 64'((a0) * 3);
  logic [32:0] w1; assign w1 = 33'(a2 >> 6);
  logic [1:0] w2; assign w2 = {((1'(w1 >> 2) % 1'd1) - ((((~w1[22] ^ (~w1[14] ~^ w1[24])) ? w0[40] : (a0[19:0] == 20'(a3 >> 93))) ? a3[80:80] : 1'(a0 >> 13)) >> a0[12:6])), 1'(~a2[32])};
  logic [7:0] w3; always_comb begin w3 = {8{1'b1}}; if ((a0[27] | w2[1])) w3 = w1[23:16]; end
  logic [1:0] w4; assign w4 = {2{((^1'(a1 >> 60)) | w3[4])}};
  logic signed [99:0] w5; always_comb begin w5 = 100'(a0); if ((((~|a3[54:49]) == a2[45]) ? (|w4[0:0]) : !w1[15])) w5 = 100'(w0); end
  logic signed [15:0] w6; assign w6 = 16'((w1) + 3);
  logic [1:0] w7; always_comb begin w7 = ((w2[1:0] ^ (2'd0 >> 3)) >> 3); if (((~w1[3] == ~a1[1]) | ((~w6[8] | (~w5[25] ? !w5[75] : a0[15])) & ((a0[20] && !w1[13]) & a3[121])))) w7 = {2{(w1[16:13] <= 4'd0)}}; end
  logic [31:0] w8; assign w8 = (~((a3[122:91] ^ 32'((a0) * 1)) << 4));
  logic [4:0] w9; assign w9 = ((a3[56:52] | {(a2[52:49] | w1[16:13]), ({1{1'b1}} >>> 1)}) << 6);
  assign ow2 = w2, ow4 = w4, ow5 = w5, ow7 = w7;
endmodule
