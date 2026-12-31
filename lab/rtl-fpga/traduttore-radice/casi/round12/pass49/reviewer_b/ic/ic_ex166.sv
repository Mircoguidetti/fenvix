//C clk=2
module ic_ex166(input clk, input signed [32:0] a0, input signed [6:0] a1, input signed [31:0] a2, input signed [31:0] a3, output [69:0] ow0, output [15:0] ow1, output [1:0] ow2, output [1:0] ow3, output [63:0] ow4, output [31:0] ow5, output [69:0] ow9);
  logic signed [69:0] w0; always_comb begin w0 = (a3[13] ? {((-(a0[26:14])) + 13'(a3 >> 18)), 57'(a2)} : ((-(70'(a2))) & ((70'(a1) - 70'(a1)) << a3[12:8]))); if (((a3[17] | ~a0[9]) & a1[2])) w0 = 70'(a3); end
  logic signed [15:0] w1; assign w1 = (((((~&a0[27:0]) != ~a3[19]) & ((!w0[48] == a2[19]) & (2'(a1 >> 4) != 2'd0))) | ((a2[30] == (~^a3[20:8])) | !a1[1])) ? a0[22:7] : ((((^w0[43:43]) ? ~a2[26] : (&a2[31:0])) ~^ (~|w0[49:49])) ? 16'((a0) >>> 3) : a3[21:6]));
  logic signed [1:0] w2; always_comb begin w2 = a1[1:0]; if ((!a2[2] && ~w1[9])) w2 = ((!a0[5] ? {(a1[3:3] & a1[4:4]), (!a3[24] ? w1[2:2] : 1'd0)} : {2{((a1[0] ? (!w0[46] | (!a0[19] | !w0[21])) : (a3[0:0] == 1'h1)) ~^ w1[6])}}) + {2{1'b1}}); end
  logic [1:0] w3; always_comb begin w3 = 2'h0; if (((~|13'(w0 >> 54)) | (!a1[2] & (a1[6:0] == a3[24:18])))) w3 = ({2{a1[6]}} | {((a1[4:4] - ~1'd0) & (a1[0:0] + a3[6:6])), 1'((a0) - 1)}); end
  logic [63:0] w4; assign w4 = {{2{a1[5]}}, 62'h158fcc4009c93879};
  logic [31:0] w5; always_ff @(posedge clk) w5 <= 32'($unsigned(w1) + 16);
  logic signed [0:0] w6; assign w6 = ~w0[28];
  logic [0:0] w7; assign w7 = (((w6[0:0] == 1'd1) || ((~a3[4] ^ !a2[15]) | (!w0[24] & !w0[33]))) | w2[1]);
  logic [69:0] w8; always_ff @(posedge clk) w8 <= w0[69:0];
  logic [69:0] w9; always_ff @(posedge clk) w9 <= ({({16{(!w2[0] ? ((~|a3[30:18]) ^ ~w3[0]) : (!a2[21] & (!w1[7] ^ ~a1[0])))}} + a0[20:5]), ((!w8[51] ? 54'd598128928 : 54'(w1)) << 36)} | (70'(a0) >>> 4));
  logic [69:0] w10; assign w10 = w9[69:0];
  assign ow0 = w0, ow1 = w1, ow2 = w2, ow3 = w3, ow4 = w4, ow5 = w5, ow9 = w9;
endmodule
