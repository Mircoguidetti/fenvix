//C clk=2
module ic_ex70(input clk, input [15:0] a0, input signed [6:0] a1, input [6:0] a2, input [30:0] a3, output [69:0] ow1, output [31:0] ow4, output [15:0] ow5, output [1:0] ow8);
  logic [7:0] w0; assign w0 = (~(~8'd0));
  logic [69:0] w1; always_comb begin w1 = (70'(w0) >>> 2'(a1 >> 0)); if ((a2[6] == ((~w0[3] && (~a0[6] ? a3[29] : w0[6])) | ((a0[12] & ~a2[4]) | (~a0[5] | !w0[5]))))) w1 = {48'(a0), (22'($signed(a0) + 1) << 7'(a3 >> 8))}; end
  logic signed [4:0] w2; always_ff @(posedge clk) w2 <= (-((((((~a0[2] ^ w1[43]) | ~a3[17]) ^ (&5'(a2 >> 2))) != ((a0[8:8] < a2[4:4]) & (~|w1[32:31]))) ? {5{(~a3[25] == a2[1])}} : (~w0[4] ? (a2[5:1] + 5'd0) : (5'(a0 >> 11) >>> 5)))));
  logic [32:0] w3; assign w3 = (((33'(((a2[6:5] == 2'd0) != ~w2[4])) + 33'((a2) - 3)) >> 5'(a3 >> 26)) << 15);
  logic [31:0] w4; always_comb begin w4 = (~32'(w2)); if (!w1[57]) w4 = (~({32{1'b1}} << a3[7:1])); end
  logic signed [15:0] w5; assign w5 = {{(a3[14:13] | a3[9:8]), ((~a3[27:25]) & (-(3'd0)))}, {(-({6'(w2), a2[5:2]})), 1'(((~w1[18] == !a0[7]) ^ (((a0[15] | a2[3]) != (~^a1[0:0])) ? w4[21] : !w4[30])))}};
  logic [63:0] w6; always_ff @(posedge clk) w6 <= (64'(w5) & 64'(a1));
  logic [63:0] w7; assign w7 = 64'hc9ddd4c1f8f13caf;
  logic [1:0] w8; assign w8 = w3[32:31];
  logic [69:0] w9; assign w9 = (-(({41'(w8), {11'(a1), 18'(a0)}} >> 57)));
  logic signed [99:0] w10; assign w10 = {100{(((!a2[3] ^ a2[1]) ? (w6[43:40] <= w2[4:1]) : !w2[2]) && ((a0[10:10] < w4[19:19]) & (|w1[54:53])))}};
  assign ow1 = w1, ow4 = w4, ow5 = w5, ow8 = w8;
endmodule
