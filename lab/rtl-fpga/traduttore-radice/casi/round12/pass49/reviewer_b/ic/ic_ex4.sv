//C clk=2
module ic_ex4(input clk, input signed [15:0] a0, input [7:0] a1, input signed [64:0] a2, input signed [15:0] a3, output [69:0] ow2, output [63:0] ow3, output [69:0] ow4, output [99:0] ow10, output [69:0] ow11);
  logic signed [69:0] w0; assign w0 = ((!a3[5] ? (((~a0[5] | (~a2[55] ? (~a1[6] ? !a3[11] : a0[10]) : (~a0[5] ^ !a3[15]))) ^ a3[10]) ? (70'(a2) << 5'(a2 >> 28)) : {70{a3[1]}}) : ((!a1[6] ^ ((7'(a1 >> 0) != a0[15:9]) | ((a0[7] ? ~a1[1] : !a0[8]) != (a2[30:28] != a1[6:4])))) ? (~a0[13] ? 70'(a0) : 70'(a0)) : 70'($signed(a3) >>> 35))) & 70'(a1));
  logic [69:0] w1; assign w1 = (~w0[8] ? 70'(a1) : 70'(a2));
  logic signed [69:0] w2; always_ff @(posedge clk) w2 <= {70{(w1[69] && ((!a2[57] && (a3[12:6] <= 7'd104)) != (9'(a0 >> 6) != a3[9:1])))}};
  logic [63:0] w3; assign w3 = (~a3[15] ? ({(49'd0 >> 3), (a3[14:0] / 15'd75)} & a2[63:0]) : 64'((~^a3[3:0])));
  logic [69:0] w4; always_comb begin w4 = ((~70'($signed(w3) + 35)) | (((70'h20d613500e9ed9d917 >>> w1[16:12]) & w1[69:0]) + (70'd1 ^ (-(w1[69:0]))))); if (((a1[7:1] < {7{1'b1}}) & a0[3])) w4 = 70'(a1); end
  logic [69:0] w5; assign w5 = 70'(!w3[43]);
  logic signed [69:0] w6; always_ff @(posedge clk) w6 <= 70'(a0);
  logic [63:0] w7; assign w7 = (({(w2[61:32] >>> 9), (a2[52:19] % 34'd49)} | w2[68:5]) >> w6[47:43]);
  logic [1:0] w8; always_ff @(posedge clk) w8 <= {(a2[55:55] & (~(w6[11:11] ^ a3[10:10]))), w7[51:51]};
  logic signed [7:0] w9; assign w9 = 8'd1;
  logic signed [99:0] w10; always_comb begin w10 = 100'(a0); if ((((~|w4[50:39]) | w8[0]) ^ !w7[38])) w10 = 100'(w9); end
  logic [69:0] w11; assign w11 = 70'(w7);
  assign ow2 = w2, ow3 = w3, ow4 = w4, ow10 = w10, ow11 = w11;
endmodule
