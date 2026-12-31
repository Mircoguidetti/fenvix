//C clk=2
module ic_ex146(input clk, input [31:0] a0, input [127:0] a1, input [2:0] a2, input [64:0] a3, output [32:0] ow2, output [32:0] ow3, output [63:0] ow5, output [99:0] ow6, output [39:0] ow8, output [4:0] ow9, output [69:0] ow10, output [39:0] ow11);
  logic [63:0] w0; always_comb begin w0 = ((-(((~^a0[17:10]) ? (64'(a2) >> 49) : ((|8'(a0 >> 23)) ? a3[63:0] : a3[63:0])))) - (64'(a2) >> 23)); if ((a2[2] ~^ (a2[2:0] != {3{1'b1}}))) w0 = 64'(a0); end
  logic [7:0] w1; assign w1 = 8'd0;
  logic [32:0] w2; assign w2 = ((-({{a0[29:19], a2[2:0]}, {19{~a2[0]}}})) >> 15);
  logic [32:0] w3; always_ff @(posedge clk) w3 <= (~{a3[42:19], 9'(a1 >> 113)});
  logic [0:0] w4; assign w4 = (&w2[14:2]);
  logic [63:0] w5; always_comb begin w5 = ((a0[22] | ~w3[18]) ? ({(~12'(w3 >> 14)), (52'(a0) - 52'h247f30cd287af)} - 64'(((((~w2[27] ? w2[16] : ~w1[5]) | a3[54]) ? (a3[38] ^ (w1[5] ? !a1[74] : w3[6])) : (~&a3[48:48])) | (w1[2] && w4[0])))) : ((64'($unsigned(a2) - 3) - (~64'(w2))) >> 2'(w4))); if (w4[0]) w5 = {(((~{45{1'b1}}) ^ (a3[50:6] | w0[48:4])) & (~45'(w3))), (-(((~|w1[6:3]) ? w2[28:10] : a0[23:5])))}; end
  logic [99:0] w6; assign w6 = ((((100'(a3) >> 20) | (100'(w0) & 100'(w3))) >>> 36) + ((((~w3[17] ^ (~a1[88] && (a3[50:49] != 2'h3))) && !w5[3]) ? (100'd1 & 100'(w3)) : {100{1'b1}}) - (w2[4] ? {94'(w1), {6{1'b1}}} : (100'(w0) << 33))));
  logic [31:0] w7; always_comb begin w7 = 32'((w6) + 16); if ((!w1[7] && a1[68])) w7 = (32'(((a1[44:26] <= 19'd259381) != (w0[52] ? ((!a1[73] || ~a1[77]) && a2[2]) : !w5[59]))) + (w5[41:10] | (-({21'd1, 11'(w1)})))); end
  logic [39:0] w8; always_ff @(posedge clk) w8 <= 40'd427357531;
  logic signed [4:0] w9; assign w9 = w3[30:26];
  logic [69:0] w10; always_ff @(posedge clk) w10 <= 70'(w9);
  logic [39:0] w11; always_ff @(posedge clk) w11 <= 40'(w1);
  assign ow2 = w2, ow3 = w3, ow5 = w5, ow6 = w6, ow8 = w8, ow9 = w9, ow10 = w10, ow11 = w11;
endmodule
