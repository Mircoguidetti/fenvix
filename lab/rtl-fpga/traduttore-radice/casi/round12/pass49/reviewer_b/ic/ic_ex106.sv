//C clk=2
module ic_ex106(input clk, input [32:0] a0, input [7:0] a1, input signed [127:0] a2, input signed [63:0] a3, output [15:0] ow0, output [0:0] ow1, output [15:0] ow2, output [0:0] ow3, output [31:0] ow4, output [39:0] ow5, output [69:0] ow7, output [63:0] ow8);
  logic signed [15:0] w0; always_comb begin w0 = 16'(a1[4]); if (a0[32]) w0 = 16'd0; end
  logic [0:0] w1; always_comb begin w1 = ~a3[12]; if (~a0[16]) w1 = (1'(a3 >> 29) ^ (a0[5:5] | (w0[9] ? (1'(a1 >> 0) ^ a1[3:3]) : (((2'(a2 >> 108) <= ~2'd0) == (a2[55] == ~w0[3])) ? a3[46:46] : a0[23:23])))); end
  logic [15:0] w2; assign w2 = (!a0[29] ? (((^a3[58:40]) ? (a3[62:47] | {16{1'b1}}) : a0[24:9]) >>> 11) : (((w0[6:5] > 2'd1) | ((~a0[29] || ~a1[3]) ~^ w0[6])) ? (16'(w1) >>> 12) : (a1[5] ? w0[15:0] : 16'($unsigned(a3) - 8))));
  logic [0:0] w3; assign w3 = w0[11];
  logic [31:0] w4; assign w4 = (((a1[5] ? 32'($signed(w1) >>> 1) : (a3[59:28] & a0[32:1])) & {32{w1[0]}}) / 32'd97);
  logic [39:0] w5; always_comb begin w5 = 40'(a1); if (a0[25]) w5 = a2[97:58]; end
  logic [15:0] w6; assign w6 = ((a3[39] & w4[26]) ? (~((16'(a3 >> 34) - w2[15:0]) & w4[23:8])) : {(12'((~w5[10] | (!w1[0] == w5[24]))) + 12'((((a0[31] | (w5[33] ~^ !w2[8])) && a2[24]) ^ (!w2[13] && (!w1[0] | (~|w3[0:0])))))), ({4{((~|a3[57:56]) ? (a2[55] | (~|w5[9:7])) : !w2[13])}} & (4'd1 - a1[3:0]))});
  logic signed [69:0] w7; always_comb begin w7 = (-(({70{1'b1}} ^ (!w2[7] ? 70'(((a1[0] ^ ((w5[6:6] != w4[0:0]) && (~a2[74] == !w4[3]))) | w1[0])) : (70'(a0) / 70'd60))))); if (a0[10]) w7 = {70{((w5[4] != !w3[0]) ? (~|a3[15:12]) : (w4[31] ^ !a0[15]))}}; end
  logic [63:0] w8; assign w8 = {64{(|w2[4:1])}};
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5, ow7 = w7, ow8 = w8;
endmodule
