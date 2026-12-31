//C clk=2
module ic_ex125(input clk, input signed [31:0] a0, input signed [127:0] a1, input [6:0] a2, input [7:0] a3, output [99:0] ow0, output [32:0] ow1, output [4:0] ow3, output [32:0] ow4, output [63:0] ow5, output [99:0] ow7, output [39:0] ow11, output [0:0] ow12);
  logic signed [99:0] w0; always_comb begin w0 = 100'(a0); if ((1'(a2 >> 4) > a1[90:90])) w0 = (((100'(a2[3]) + (100'(a2) ^ 100'd1)) - ((100'(a0) % 100'd19) - 100'($signed(a3) - 50))) / 100'd61); end
  logic signed [32:0] w1; assign w1 = (((a1[80] | ((a1[113:106] < ~8'd3) != a1[82])) ? 33'(a3) : {(-(12'd1)), {17'(a2), 4'(a1 >> 57)}}) | (33'($unsigned(a0) >>> 16) & (~(33'(a0) | a1[90:58]))));
  logic signed [39:0] w2; always_ff @(posedge clk) w2 <= {40{(!a0[31] | (a2[6] ? !a0[0] : a3[5]))}};
  logic [4:0] w3; assign w3 = ((a3[4:0] == {5{1'b1}}) ? (((w0[43:39] / 5'd23) ^ 5'(!w2[38])) >>> a3[3:2]) : {{(w0[49:48] & w0[95:94]), ((~|a2[4:3]) ? a2[1:1] : 1'(w1 >> 4))}, (((~&w2[33:31]) || ~w1[25]) ? (((~w1[22] == a0[25]) && !w0[33]) ? w0[59:58] : 2'(w1 >> 9)) : {2{((a2[2] ~^ !a0[17]) || (!a1[52] ? (^a3[6:0]) : w0[33]))}})});
  logic [32:0] w4; always_comb begin w4 = ({23'(a3), a0[25:16]} - 33'($unsigned(a3) * 16)); if ((~w2[16] || (~|w0[45:44]))) w4 = (~((~(!w3[0] ? 33'hf2a52bd2 : 33'(w0 >> 37))) ^ 33'(a0))); end
  logic signed [63:0] w5; always_comb begin w5 = (~({64{(~|5'(a2 >> 0))}} << 64)); if (a3[0]) w5 = ((~64'($unsigned(a2) + 32)) | 64'($signed(w2) + 1)); end
  logic [4:0] w6; always_comb begin w6 = w4[8:4]; if (w5[20]) w6 = {{((!a2[4] ? w2[7:7] : a1[80:80]) + {1{a2[0]}}), {{1{((a2[0] & a0[28]) ^ (((~^a1[32:31]) && !a1[54]) ^ w0[72]))}}, a1[45:45]}}, (2'((~w3[1] & ((w0[81:75] > 7'd0) | ~w0[41]))) << 2'(w1 >> 31))}; end
  logic [99:0] w7; assign w7 = (((((~^a2[5:4]) | (~^w3[4:2])) && w0[60]) && (a1[25:24] < 2'd2)) ? 100'(w1) : 100'(a3));
  logic signed [39:0] w8; always_ff @(posedge clk) w8 <= (~(-((~(40'(a2) & 40'(w4))))));
  logic [0:0] w9; always_comb begin w9 = (w6[2] ~^ ~a0[12]); if (a3[3]) w9 = 1'($signed(a0) - 1); end
  logic [32:0] w10; always_ff @(posedge clk) w10 <= 33'((a2) - 1);
  logic [39:0] w11; always_comb begin w11 = ({40{!w3[3]}} - (({31'(w3), 9'(w3)} % 40'd69) % 40'd5)); if ((!w8[39] != (~&w2[31:24]))) w11 = ~40'd1; end
  logic signed [0:0] w12; always_comb begin w12 = ((2'(w5 >> 58) <= a2[3:2]) ? (((!w3[3] && a0[6]) ^ (~w3[3] && ~w0[66])) & (w0[68:65] != w0[15:12])) : w0[56]); if (((w8[39] && !w7[46]) ^ a3[5])) w12 = (w1[20] ? {1{w0[93]}} : w10[23:23]); end
  assign ow0 = w0, ow1 = w1, ow3 = w3, ow4 = w4, ow5 = w5, ow7 = w7, ow11 = w11, ow12 = w12;
endmodule
