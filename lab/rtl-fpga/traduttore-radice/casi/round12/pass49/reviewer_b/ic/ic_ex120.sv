//C clk=2
module ic_ex120(input clk, input [62:0] a0, input [64:0] a1, input [32:0] a2, input [15:0] a3, output [4:0] ow1, output [15:0] ow10, output [32:0] ow11, output [0:0] ow12, output [1:0] ow13);
  logic [63:0] w0; assign w0 = {(a3[0] ? {58{((a1[61:61] >= 1'(a2 >> 2)) ^ a1[3])}} : 58'(a2)), {((a0[48:46] ^ a0[35:33]) << 0), a2[11:9]}};
  logic signed [4:0] w1; always_comb begin w1 = {a1[6:5], {3{a3[12]}}}; if (~w0[36]) w1 = (-((5'($signed(a0) - 2) & a0[42:38]))); end
  logic [4:0] w2; assign w2 = (~(~((-(w0[8:4])) ^ (a2[5:1] % 5'd25))));
  logic [99:0] w3; assign w3 = 100'(a0);
  logic [0:0] w4; assign w4 = a2[11];
  logic signed [32:0] w5; always_comb begin w5 = (((~(w3[62:30] >>> 5)) << 33) << 5); if (!w2[2]) w5 = ((~(-(33'((w2[4] ? ~w1[3] : w1[1]))))) & 33'(w1)); end
  logic [63:0] w6; always_comb begin w6 = 64'(a3); if (!a3[3]) w6 = ((64'(w2) << a1[19:13]) - 64'(w5)); end
  logic signed [4:0] w7; assign w7 = a2[27:23];
  logic signed [0:0] w8; assign w8 = (((!w5[11] ? (w4[0:0] != w1[1:1]) : (w7[1] ^ w3[0])) != ((!w7[0] & w3[68]) ^ !w2[0])) ? (!w1[4] == (a3[9] ^ ~w5[29])) : (~w5[9] & a2[17]));
  logic [99:0] w9; assign w9 = (100'((a2) >>> 50) >> 33);
  logic [15:0] w10; assign w10 = (~16'($signed(w9) - 8));
  logic signed [32:0] w11; always_comb begin w11 = (-(((w7[3] | ((w9[87] | (~|w9[69:42])) == ((a3[5] ^ a0[31]) == ~w9[30]))) ? 33'($unsigned(w2) * 3) : {15'd1, (18'd69501 ^ 18'(w2))}))); if (!w10[12]) w11 = 33'((w1[0] | (~&w9[15:13]))); end
  logic signed [0:0] w12; always_comb begin w12 = w11[18]; if (~w0[16]) w12 = (~(!w7[1] ? (~(~a0[31] ? {1{1'b1}} : a2[32:32])) : ((1'(w10 >> 8) ^ a2[12:12]) - 1'((a0) * 1)))); end
  logic [1:0] w13; assign w13 = (-((w2[1] ? {((w4[0] ^ ((~^a1[38:35]) == (w8[0:0] >= w12[0:0]))) ? 1'd0 : w0[44:44]), (w0[57:57] ^ 1'd0)} : 2'd1)));
  assign ow1 = w1, ow10 = w10, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
