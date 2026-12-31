//C clk=2
module ic_ex109(input clk, input signed [64:0] a0, input [32:0] a1, input signed [64:0] a2, input signed [32:0] a3, output [15:0] ow0, output [32:0] ow1, output [7:0] ow4, output [0:0] ow5, output [4:0] ow7, output [0:0] ow8);
  logic [15:0] w0; assign w0 = a2[32:17];
  logic signed [32:0] w1; assign w1 = (~33'd1 << 25);
  logic signed [69:0] w2; always_ff @(posedge clk) w2 <= 70'(a0);
  logic signed [32:0] w3; always_comb begin w3 = ((|w0[7:5]) ? ((33'(!a1[24]) | (((a3[15] ^ !a2[0]) && ~a0[18]) ? ~33'd1 : a2[48:16])) | ((w2[38:6] | 33'(w0)) >> 17)) : (a2[44:12] ^ (33'(w0) | (33'(w0) + w2[61:29])))); if (w1[21]) w3 = 33'($signed(w0) - 16); end
  logic signed [7:0] w4; assign w4 = a1[30:23];
  logic [0:0] w5; always_comb begin w5 = (&a2[50:48]); if (~a0[56]) w5 = (((~a1[6:6]) & (!w1[30] ? (((a0[40:40] < 1'd1) | ~w1[17]) ? {1{1'b1}} : a1[30:30]) : (1'(w2 >> 20) & 1'd0))) | a2[46:46]); end
  logic signed [99:0] w6; always_comb begin w6 = ({35'(w3), {65{(a1[24:1] < 24'(a2 >> 18))}}} >> 0); if ((!a3[30] ^ (w0[0] ~^ !w0[8]))) w6 = 100'(a1); end
  logic [4:0] w7; assign w7 = (!a1[14] ? w6[18:14] : a3[22:18]);
  logic [0:0] w8; always_comb begin w8 = ((a2[62:27] <= 36'd1) & ~w1[9]); if ((2'(w4 >> 0) == 2'd0)) w8 = ((w1[30] & w0[6]) ? w5[0:0] : {1{(|w3[27:20])}}); end
  logic [99:0] w9; assign w9 = {a0[58:5], 46'(w4)};
  assign ow0 = w0, ow1 = w1, ow4 = w4, ow5 = w5, ow7 = w7, ow8 = w8;
endmodule
