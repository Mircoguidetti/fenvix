//C clk=2
module ic_ex178(input clk, input signed [63:0] a0, input signed [15:0] a1, input [2:0] a2, input [15:0] a3, output [99:0] ow0, output [32:0] ow1, output [4:0] ow2, output [39:0] ow3, output [15:0] ow4, output [63:0] ow5, output [0:0] ow6, output [32:0] ow8, output [0:0] ow10, output [69:0] ow11, output [0:0] ow12, output [0:0] ow13);
  logic signed [99:0] w0; assign w0 = (100'(a1) - 100'((a1[11] | a3[14])));
  logic signed [32:0] w1; always_comb begin w1 = ((~(-((33'(a1) & w0[52:20])))) << 27); if (((((a2[1:1] > 1'd1) ^ a0[47]) & (~a1[4] == a2[1])) ? w0[81] : a0[38])) w1 = 33'(a1); end
  logic signed [4:0] w2; assign w2 = w1[30:26];
  logic signed [39:0] w3; always_ff @(posedge clk) w3 <= a0[43:4];
  logic [15:0] w4; always_comb begin w4 = (~((w1[16:1] & (a3[15:0] | 16'(a2))) << w2[3:2])); if ((3'(a0 >> 36) > ~3'd3)) w4 = ({16{!a1[7]}} ^ (((16'hf3b0 >>> 9) - w1[27:12]) >> w1[8:4])); end
  logic signed [63:0] w5; always_ff @(posedge clk) w5 <= (64'(w4) >>> 61);
  logic [0:0] w6; always_ff @(posedge clk) w6 <= a2[2];
  logic [4:0] w7; always_comb begin w7 = (-(((a0[22] ? 5'(w6) : (a0[61:57] >> a1[10:6])) >>> a1[12:6]))); if (((((!w4[5] ^ !a2[2]) & (&w2[4:2])) ~^ ~w5[53]) & ((w0[20] != (|1'(w4 >> 9))) & (&w4[6:2])))) w7 = (({w4[6:4], (~w3[34:33])} ^ a0[19:15]) >>> 2); end
  logic [32:0] w8; always_ff @(posedge clk) w8 <= (~33'(a0 >> 18));
  logic [39:0] w9; assign w9 = ({((18'(w4) >>> 9) ^ 18'($unsigned(a1) + 1)), w0[44:23]} + 40'(w8));
  logic [0:0] w10; always_comb begin w10 = !w2[0]; if (w9[13]) w10 = (~(((a2[2:0] <= 3'd1) ? ((a3[11:7] >= ~5'd3) ? w2[0:0] : w3[15:15]) : w7[2:2]) >>> 1)); end
  logic [69:0] w11; assign w11 = (((70'(w7) & 70'($signed(a0) * 3)) & {70{((~a1[15] | (w0[21] ^ (w9[18:18] <= 1'd0))) & w3[1])}}) / 70'd79);
  logic [0:0] w12; always_comb begin w12 = a3[1]; if (!w10[0]) w12 = ((w3[28] ? (-(1'((a2) * 1))) : w5[23:23]) & 1'(w9 >> 30)); end
  logic [0:0] w13; assign w13 = (a3[13] != (a2[2:2] == {1{1'b1}}));
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5, ow6 = w6, ow8 = w8, ow10 = w10, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
