//C clk=2
module ic_ex31(input clk, input [7:0] a0, input signed [62:0] a1, input signed [7:0] a2, input signed [15:0] a3, output [99:0] ow0, output [32:0] ow1, output [0:0] ow2, output [4:0] ow3, output [4:0] ow5, output [4:0] ow6, output [7:0] ow7, output [4:0] ow8, output [39:0] ow9, output [69:0] ow10, output [1:0] ow11);
  logic [99:0] w0; assign w0 = (100'(a3) | ((100'(a1) | (100'd0 + 100'(a2))) << 95));
  logic signed [32:0] w1; always_ff @(posedge clk) w1 <= {w0[25:15], 22'($signed(a0) - 11)};
  logic [0:0] w2; assign w2 = (w1[4] & !a2[3]);
  logic [4:0] w3; assign w3 = a3[9:5];
  logic [32:0] w4; always_comb begin w4 = (~({21'(a3), 12'(w3)} - (33'(a3) << 7'(a1 >> 41)))); if (a0[1]) w4 = {33{~a1[31]}}; end
  logic signed [4:0] w5; always_ff @(posedge clk) w5 <= (-(((~5'h1f) >> 6)));
  logic [4:0] w6; always_ff @(posedge clk) w6 <= 5'(~w3[1]);
  logic signed [7:0] w7; always_ff @(posedge clk) w7 <= 8'(((w6[3:0] > 4'd10) | w2[0]));
  logic [4:0] w8; always_ff @(posedge clk) w8 <= (5'((w3[1] | a0[7])) | 5'((w7[4:2] > 3'd1)));
  logic [39:0] w9; assign w9 = 40'(w8);
  logic signed [69:0] w10; assign w10 = (~((~70'((w5) >>> 1)) ^ (70'(a1) & ((((a0[2] | (a0[6] ^ w0[40])) ^ !w3[2]) != ~w1[11]) ? 70'(w5) : {70{1'b1}}))));
  logic signed [1:0] w11; assign w11 = (2'($unsigned(w10) * 1) ^ ((~2'd0) - (~{a2[6:6], w3[4:4]})));
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow3 = w3, ow5 = w5, ow6 = w6, ow7 = w7, ow8 = w8, ow9 = w9, ow10 = w10, ow11 = w11;
endmodule
