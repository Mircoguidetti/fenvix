//C clk=2
module ic_ex66(input clk, input [30:0] a0, input [2:0] a1, input signed [63:0] a2, input [15:0] a3, output [31:0] ow1, output [0:0] ow2, output [15:0] ow3, output [0:0] ow4, output [32:0] ow10);
  logic [63:0] w0; assign w0 = {~14'd0, 50'($unsigned(a0) * 3)};
  logic signed [31:0] w1; always_ff @(posedge clk) w1 <= 32'(a0);
  logic [0:0] w2; assign w2 = (^45'(w0 >> 18));
  logic [15:0] w3; assign w3 = 16'(!w0[51]);
  logic signed [0:0] w4; always_comb begin w4 = a2[39]; if (a2[56]) w4 = ((((a1[0:0] <= 1'd0) ^ (~w1[31] == (a0[7:5] != a2[40:38]))) ~^ w2[0]) ? (!w1[4] ? 1'd0 : {1{(|w1[9:9])}}) : ((~a1[2] ? (w0[49:49] - w2[0:0]) : 1'($signed(w1) * 0)) << 1)); end
  logic [63:0] w5; always_comb begin w5 = w0[63:0]; if ((w4[0:0] > {1{1'b1}})) w5 = ((((w3[6] ^ (!a1[1] ^ w3[5])) && a0[9]) != ~a2[21]) ? (({~4'd3, 60'(a0)} | 64'(w4)) << 11) : ((64'((a1) * 32) << 5'(a1)) << 7'(w2))); end
  logic signed [0:0] w6; assign w6 = (11'(a3 >> 5) >= ~11'd3);
  logic [15:0] w7; assign w7 = ({((~w5[32:21]) + 12'($signed(w3) * 6)), (4'(w6) & (w0[10:7] >> 4))} >> 8);
  logic [31:0] w8; always_comb begin w8 = (~32'(w6)); if ((a3[5:5] < {1{1'b1}})) w8 = ((({32{1'b1}} ^ (a0[2] ? 32'(a3) : 32'(a1))) - ((32'(w7) ^ 32'(w2)) << 33)) | ((32'(a3) / 32'd26) & {32{((w2[0:0] >= 1'd0) ^ w5[50])}})); end
  logic [99:0] w9; assign w9 = 100'(w0);
  logic [32:0] w10; assign w10 = {33{~w5[16]}};
  assign ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow10 = w10;
endmodule
