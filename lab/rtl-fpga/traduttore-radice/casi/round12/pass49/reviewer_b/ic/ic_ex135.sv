//C clk=2
module ic_ex135(input clk, input signed [31:0] a0, input [0:0] a1, input signed [62:0] a2, input [7:0] a3, output [4:0] ow0, output [39:0] ow2, output [7:0] ow3, output [15:0] ow7, output [63:0] ow8);
  logic [4:0] w0; always_comb begin w0 = 5'(a1); if (((a0[25:12] < ~14'd0) | !a0[4])) w0 = (((a0[17:16] != 2'h3) ~^ (a2[39:27] == 13'h5e4)) ? 5'(a1) : a0[5:1]); end
  logic [39:0] w1; assign w1 = 40'hcf72ef4622;
  logic [39:0] w2; assign w2 = (((~a2[61] ? a2[39:0] : (~40'(a3))) ^ ((w1[39:0] & 40'(a3)) ^ {40{(((a2[56:22] != 35'(w0)) | a0[11]) || w1[25])}})) & 40'(w0));
  logic [7:0] w3; assign w3 = 8'(a2 >> 17);
  logic [0:0] w4; assign w4 = ((w0[2] == ~a0[23]) ~^ (!w2[23] | ((w0[3] | !a2[20]) ? (!a1[0] != a2[13]) : ~w3[5])));
  logic signed [0:0] w5; always_comb begin w5 = a3[2]; if (w2[0]) w5 = (a2[10:10] ^ 1'(a3 >> 4)); end
  logic [4:0] w6; always_comb begin w6 = 5'(w4); if (((((w2[30] ^ a1[0]) ^ (a2[50] & w2[10])) & w3[2]) ? ~w1[7] : w5[0])) w6 = (5'($signed(w1) >>> 3) + w3[6:2]); end
  logic [15:0] w7; assign w7 = (16'(w3) | (((~16'd24464) & {13'(w6), w0[4:2]}) ^ (~a3[0] ? (16'(w5) & 16'(w2 >> 0)) : {1'(a3 >> 1), 15'(a2 >> 39)})));
  logic [63:0] w8; assign w8 = ((~{64{w4[0]}}) % 64'd87);
  assign ow0 = w0, ow2 = w2, ow3 = w3, ow7 = w7, ow8 = w8;
endmodule
