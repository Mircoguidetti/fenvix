//C clk=2
module ic_ex184(input clk, input [89:0] a0, input signed [32:0] a1, input signed [32:0] a2, input [64:0] a3, output [15:0] ow1, output [7:0] ow2, output [63:0] ow3, output [7:0] ow4, output [69:0] ow5, output [1:0] ow7, output [0:0] ow8, output [15:0] ow10, output [0:0] ow11, output [69:0] ow12, output [69:0] ow13);
  logic signed [63:0] w0; assign w0 = 64'(a1);
  logic [15:0] w1; assign w1 = ({{a0[67:67], a1[16:7]}, (w0[18:14] ^ ({5{1'b1}} ^ 5'(a3 >> 50)))} & (a3[9] ? ({16{~w0[53]}} & (~a0[66:51])) : (~a0[27:12])));
  logic [7:0] w2; always_ff @(posedge clk) w2 <= 8'($unsigned(w0) * 1);
  logic [63:0] w3; assign w3 = (~64'(a3[64]));
  logic [7:0] w4; always_comb begin w4 = ((5'(w0 >> 17) == 5'd1) ? 8'he4 : {8{(10'(w1 >> 4) > {10{1'b1}})}}); if ((~w2[4] || (a3[38:2] > ~37'd0))) w4 = {8{(w1[8] == ((~|2'(a2 >> 2)) && (w1[12:0] < 13'd0)))}}; end
  logic signed [69:0] w5; always_comb begin w5 = 70'd0; if (!w1[13]) w5 = (~a0[71:2]); end
  logic [1:0] w6; assign w6 = ((a3[20:19] ^ (~a3[21] ? (~a1[25:24]) : (~2'd1))) + ({w1[2:2], (~w2[5:5])} | 2'(~a1[20])));
  logic [1:0] w7; always_comb begin w7 = ((~a2[17] & (((w5[34] | ~a2[25]) || (~a1[26] ? a0[15] : a3[10])) ~^ (a2[19:18] >= 2'd1))) ? ((~{w3[35:35], a1[20:20]}) >>> a1[8:2]) : 2'($unsigned(w0) * 1)); if ((|w3[25:23])) w7 = (((2'($signed(a2) >>> 1) >>> a3[47:43]) | w2[3:2]) & (((a0[67:66] | {2{1'b1}}) - {2{!w3[16]}}) << w1[10:9])); end
  logic [0:0] w8; always_comb begin w8 = (~^3'(a2 >> 0)); if ((!w6[1] ? (w1[5] & ((!w5[67] ? w3[26] : w3[1]) ^ (w7[1] == w7[0]))) : ~w1[8])) w8 = ((w7[1:0] == w3[41:40]) ? (!w4[5] ? ((!a1[3] ? w2[3:3] : w3[24:24]) + {1{(((w7[1:1] >= w2[2:2]) & ((a0[66:61] >= 6'd1) || (~&w0[41:21]))) ~^ (((&w7[1:1]) != w7[1]) | w0[56]))}}) : 1'd1) : w7[0:0]); end
  logic signed [32:0] w9; assign w9 = {{23{1'b1}}, 10'(w2)};
  logic [15:0] w10; always_comb begin w10 = 16'(w4); if (!w8[0]) w10 = 16'($unsigned(w8) + 1); end
  logic [0:0] w11; always_comb begin w11 = ((^w9[12:8]) | (~&w10[15:12])); if ((~w8[0] ^ (w0[25:25] <= 1'h1))) w11 = a1[13:13]; end
  logic [69:0] w12; assign w12 = (70'(w11) | (-((70'($signed(a1) + 3) & {70{(&w5[56:53])}}))));
  logic [69:0] w13; assign w13 = 70'(!w3[52]);
  assign ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5, ow7 = w7, ow8 = w8, ow10 = w10, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
