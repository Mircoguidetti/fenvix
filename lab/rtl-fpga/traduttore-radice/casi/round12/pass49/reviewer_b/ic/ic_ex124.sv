//C clk=2
module ic_ex124(input clk, input [15:0] a0, input signed [31:0] a1, input signed [32:0] a2, input [2:0] a3, output [69:0] ow0, output [69:0] ow2, output [32:0] ow5);
  logic signed [69:0] w0; assign w0 = 70'(a1);
  logic signed [4:0] w1; always_comb begin w1 = (({1'($signed(a2) * 3), 4'(a3)} & ({5{!a0[14]}} | 5'(((a1[25] & (~w0[53] & (~a1[23] != ~w0[27]))) & (w0[39:30] == 10'd0))))) + 5'((a1) * 2)); if (~a3[2]) w1 = {((^12'(a0 >> 4)) ? a0[6:5] : (a2[29] ? a0[4:3] : (~w0[43:42]))), (-((!w0[52] ? (-(a2[21:19])) : (a1[10:8] / 3'd7))))}; end
  logic [69:0] w2; always_comb begin w2 = ((4'(w0 >> 35) == 4'd1) ? (((~70'd0 & 70'(a2)) ^ {61'(w1), 9'd498}) ^ {70{((~&a1[23:5]) != (a0[6:5] < a2[9:8]))}}) : 70'(a3)); if (((~a2[23] != (a0[13] & w1[4])) ^ ((~^a1[15:13]) ? !a2[7] : (~a0[6] & (a3[1] & ~w1[1]))))) w2 = 70'($signed(w1) * 3); end
  logic [0:0] w3; assign w3 = a1[12];
  logic [1:0] w4; assign w4 = a0[4:3];
  logic [32:0] w5; always_ff @(posedge clk) w5 <= ((w4[1] != (^w4[1:0])) ? 33'(a1) : (((33'(w1) >> 17) % 33'd6) - {27'(a1 >> 4), ({6{1'b1}} << w0[9:3])}));
  logic signed [99:0] w6; assign w6 = 100'($unsigned(a2) >>> 3);
  logic [39:0] w7; assign w7 = {((w1[4:2] >= 3'(w4)) ? (w3[0] ? {w1[3:3], 2'd1} : 3'($unsigned(w3) - 1)) : {(~a0[1:1]), (w1[4:3] | w5[22:21])}), {37{!w5[23]}}};
  logic signed [31:0] w8; always_comb begin w8 = ({32{((w0[42:38] != 5'(a3)) ? ((w2[18:18] <= ~1'd1) && !w4[0]) : ~w3[0])}} ^ 32'd603469339); if ((^1'(w4 >> 0))) w8 = 32'($signed(w3) >>> 1); end
  logic [15:0] w9; always_ff @(posedge clk) w9 <= 16'(w6 >> 54);
  assign ow0 = w0, ow2 = w2, ow5 = w5;
endmodule
