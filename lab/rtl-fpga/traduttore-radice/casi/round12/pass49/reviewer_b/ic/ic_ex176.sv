//C clk=2
module ic_ex176(input clk, input signed [32:0] a0, input [63:0] a1, input signed [2:0] a2, input [62:0] a3, output [4:0] ow1, output [39:0] ow3);
  logic [7:0] w0; assign w0 = {8{(~^a0[28:0])}};
  logic [4:0] w1; always_comb begin w1 = ((a0[14:10] & (~(w0[4] ? 5'(a0 >> 6) : a3[56:52]))) << a3[7:6]); if (~a2[2]) w1 = (({4'd0, {1{(((~a0[32] ^ (a0[9:3] == 7'(a2))) & ~a1[29]) && (!a0[1] | a0[24]))}}} << a1[36:35]) + (a0[1] ? (-((~w0[7:3]))) : (a3[13] ? {4'd0, w0[4:4]} : (a1[19:15] + 5'(a0 >> 1))))); end
  logic [32:0] w2; assign w2 = (~33'($signed(a3) >>> 16));
  logic [39:0] w3; assign w3 = 40'(w0);
  logic [69:0] w4; assign w4 = ~70'd1;
  logic [1:0] w5; always_comb begin w5 = ((2'(a0[17]) & ((!w4[30] & (w4[36] ~^ a3[38])) ? a3[18:17] : 2'((^a1[59:56])))) >> 7'(a2)); if (a3[50]) w5 = ({(!w0[1] ? ((w3[30] ~^ !a3[43]) ? w0[0:0] : a0[11:11]) : ((a1[41:39] <= 3'd0) ? w4[62:62] : w1[0:0])), ((~a3[34:34]) ^ 1'($unsigned(a1) >>> 1))} ^ {(a3[47:47] >> 1), (1'd0 / 1'd1)}); end
  logic signed [15:0] w6; always_comb begin w6 = a0[17:2]; if ((~|w3[9:2])) w6 = 16'h29d0; end
  assign ow1 = w1, ow3 = w3;
endmodule
