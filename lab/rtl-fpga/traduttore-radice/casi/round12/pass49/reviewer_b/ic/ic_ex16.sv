//C clk=2
module ic_ex16(input clk, input [7:0] a0, input [32:0] a1, input [0:0] a2, input signed [127:0] a3, output [4:0] ow0, output [7:0] ow1, output [1:0] ow2, output [15:0] ow3, output [32:0] ow4, output [4:0] ow5, output [31:0] ow6, output [69:0] ow7, output [7:0] ow8, output [32:0] ow10, output [1:0] ow11, output [39:0] ow12, output [39:0] ow13);
  logic signed [4:0] w0; always_ff @(posedge clk) w0 <= (((&a0[4:2]) ? ({a0[7:4], 1'd0} >> 2'(a3 >> 10)) : 5'd13) >>> a3[43:37]);
  logic [7:0] w1; assign w1 = (-({8{1'b1}}));
  logic signed [1:0] w2; assign w2 = (a2[0] ? (((~^w1[4:3]) == (w1[4] ~^ (w0[1] ? (w1[7:2] > 6'h24) : (a3[97] ^ a0[1])))) ? {(~a0[3] ? ~1'd1 : w0[3:3]), (~a1[31] ? a3[10:10] : 1'd0)} : {w1[3:3], (w0[1:1] & a1[25:25])}) : {2{~a2[0]}});
  logic [15:0] w3; always_ff @(posedge clk) w3 <= 16'(a0);
  logic [32:0] w4; assign w4 = ({13'(a2), {(~w3[15] ? 7'd107 : a3[89:83]), ((5'(a3 >> 10) != 5'd0) ? 13'd6315 : 13'(a2))}} ^ (33'(a2) - (~((w2[1:0] >= 2'd0) ? 33'(a2) : 33'(a2)))));
  logic [4:0] w5; assign w5 = (5'(w2) / 5'd29);
  logic signed [31:0] w6; assign w6 = a1[31:0];
  logic [69:0] w7; assign w7 = 70'(~w4[16]);
  logic signed [7:0] w8; assign w8 = {8{(w7[55:52] != ~4'd2)}};
  logic [7:0] w9; assign w9 = {4'((w7) + 3), 4'((w4) * 3)};
  logic [32:0] w10; always_ff @(posedge clk) w10 <= (-({{w1[6:1], ((((~&w2[1:0]) ? w7[51] : (|w2[1:1])) | (~&102'(a3 >> 17))) ? 15'(a2) : 15'(w5))}, w6[11:0]}));
  logic signed [1:0] w11; always_ff @(posedge clk) w11 <= ((-({~1'd0, w0[1:1]})) & (w8[5:4] >> a1[25:21]));
  logic signed [39:0] w12; always_ff @(posedge clk) w12 <= (40'(w8) ^ (({17'(w2), a1[28:6]} << 5'(w2)) >>> 5'(a2)));
  logic signed [39:0] w13; assign w13 = 40'(((w10[11] & !w1[2]) && (~^w12[15:14])));
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5, ow6 = w6, ow7 = w7, ow8 = w8, ow10 = w10, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
