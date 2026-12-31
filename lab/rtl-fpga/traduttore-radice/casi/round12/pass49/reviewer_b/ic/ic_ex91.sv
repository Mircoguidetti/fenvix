//C clk=2
module ic_ex91(input clk, input [2:0] a0, input signed [15:0] a1, input [89:0] a2, input signed [30:0] a3, output [39:0] ow0, output [31:0] ow4, output [39:0] ow5, output [0:0] ow9, output [15:0] ow11, output [32:0] ow12);
  logic [39:0] w0; assign w0 = ((a0[2] != a0[0]) ? 40'd1 : 40'((a3) + 3));
  logic signed [32:0] w1; always_comb begin w1 = 33'd0; if (a3[7]) w1 = 33'(a0); end
  logic [31:0] w2; assign w2 = {32{~w0[28]}};
  logic [63:0] w3; always_ff @(posedge clk) w3 <= (a2[72] ? {28'($unsigned(a1) + 1), {{8'h91, 21'd1}, (w1[18:12] % 7'd63)}} : {16'($signed(w0) >>> 8), ((!a2[12] ? 48'(w2) : 48'(a3)) + (-(48'(w0))))});
  logic signed [31:0] w4; assign w4 = 32'(a3);
  logic [39:0] w5; always_comb begin w5 = (({(-(a3[19:1])), (a2[40:20] / 21'd19)} & a2[42:3]) & {30'((w2) - 15), (-(a1[12:3]))}); if ((a2[70] | ((~^w2[31:0]) ^ w1[15]))) w5 = {29'($signed(w0) * 1), ({w2[4:2], 8'($unsigned(a2) - 1)} ^ ((11'(w2 >> 3) >>> 10) / 11'd92))}; end
  logic [39:0] w6; assign w6 = (-(w3[46:7]));
  logic [39:0] w7; always_comb begin w7 = ((!w5[9] ? (40'(w3 >> 19) ^ (40'(a0) | 40'(w3 >> 17))) : 40'((((~w1[31] | (a0[2:1] == 2'd1)) ~^ w4[3]) | (!w6[38] != (~^w4[26:25]))))) << 5'(a3 >> 1)); if ((~^1'(a0 >> 1))) w7 = (40'((w6) * 20) | 40'($unsigned(a2) >>> 3)); end
  logic signed [31:0] w8; assign w8 = a2[71:40];
  logic signed [0:0] w9; assign w9 = (w2[10] ^ (~w8[5] ? w6[37] : ~w6[36]));
  logic signed [32:0] w10; assign w10 = (33'(a1) & {(8'(w6 >> 27) & (~8'h7d)), 25'(w4 >> 6)});
  logic [15:0] w11; assign w11 = ((((a3[23:8] - w8[29:14]) % 16'd55) >> 16) | 16'($unsigned(a3) + 1));
  logic signed [32:0] w12; assign w12 = 33'(w11);
  assign ow0 = w0, ow4 = w4, ow5 = w5, ow9 = w9, ow11 = w11, ow12 = w12;
endmodule
