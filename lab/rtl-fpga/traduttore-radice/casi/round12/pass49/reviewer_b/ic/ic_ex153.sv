//C clk=2
module ic_ex153(input clk, input signed [15:0] a0, input [15:0] a1, input [7:0] a2, input [0:0] a3, output [39:0] ow1, output [63:0] ow4, output [0:0] ow5, output [99:0] ow6, output [63:0] ow7, output [0:0] ow8, output [99:0] ow10, output [15:0] ow11, output [0:0] ow12, output [7:0] ow13);
  logic [39:0] w0; assign w0 = ((40'($signed(a3) >>> 1) ^ ((~40'(a0)) & 40'(a1))) + (((40'(a1) - 40'(a1)) - (40'(a3) >> a0[12:6])) ^ {40{(a3[0:0] > {1{1'b1}})}}));
  logic [39:0] w1; assign w1 = 40'(a0);
  logic [1:0] w2; always_comb begin w2 = w0[24:23]; if (a3[0]) w2 = ({1'((w0) >>> 3), (~a2[4] ? (a0[4:4] << a1[15:11]) : (a3[0:0] << a1[7:3]))} ^ {2{!a0[7]}}); end
  logic [32:0] w3; assign w3 = 33'd1;
  logic [63:0] w4; assign w4 = 64'((w1) * 1);
  logic [0:0] w5; always_comb begin w5 = (a2[0] == ((w2[0] ? w3[10] : (~|a0[11:8])) ? a0[14] : (a3[0:0] == a1[13:13]))); if ((^a0[15:0])) w5 = w0[9:9]; end
  logic signed [99:0] w6; always_ff @(posedge clk) w6 <= (100'(a2) & (~{(53'(w3) >>> 7), (47'(w3) | 47'(a3))}));
  logic [63:0] w7; assign w7 = (64'(a3) & {64{~w5[0]}});
  logic signed [0:0] w8; assign w8 = ~w4[35];
  logic [39:0] w9; always_comb begin w9 = (40'habfb49c030 - (-((~{40{!a3[0]}})))); if (((w5[0] & ((!w8[0] == ~a3[0]) ? (w4[34:0] > {35{1'b1}}) : !w7[12])) | (w8[0:0] >= 1'd0))) w9 = (w3[0] ? (~a1[12] ? {40{(((!w6[81] ~^ (37'(w1 >> 2) != {37{1'b1}})) | (~w1[2] != (^a2[2:2]))) ^ w1[14])}} : 40'($unsigned(w3) * 3)) : 40'(a3)); end
  logic [99:0] w10; always_comb begin w10 = (-((({100{w5[0]}} >>> w9[20:16]) & 100'(w8)))); if ((!w1[0] | (w0[37] ~^ (w6[26] && (!w2[0] | ~w3[25]))))) w10 = (100'hb0342bdb04aaba86fa6e2fbac % 100'd6); end
  logic [15:0] w11; assign w11 = (~(((~16'd3 ^ a1[15:0]) | (16'(w10 >> 82) ^ w9[31:16])) & (16'd0 + (16'(w3 >> 9) | a0[15:0]))));
  logic [0:0] w12; always_ff @(posedge clk) w12 <= ((^w2[0:0]) ~^ (((!w9[36] != ~w9[24]) & !w10[28]) & (1'(w6 >> 36) > 1'd0)));
  logic [7:0] w13; assign w13 = 8'(a3);
  assign ow1 = w1, ow4 = w4, ow5 = w5, ow6 = w6, ow7 = w7, ow8 = w8, ow10 = w10, ow11 = w11, ow12 = w12, ow13 = w13;
endmodule
