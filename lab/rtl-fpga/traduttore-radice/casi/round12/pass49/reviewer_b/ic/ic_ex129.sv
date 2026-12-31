//C clk=2
module ic_ex129(input clk, input signed [89:0] a0, input [63:0] a1, input [31:0] a2, input signed [7:0] a3, output [69:0] ow0, output [32:0] ow1, output [32:0] ow5, output [0:0] ow6, output [32:0] ow7, output [4:0] ow8, output [63:0] ow10, output [1:0] ow11);
  logic [69:0] w0; always_comb begin w0 = {(-((-({25{((!a3[3] ? (a1[37:1] == 37'(a3)) : (a2[14:12] < a3[5:3])) & (~a1[42] ~^ ((&a3[6:3]) | a2[21])))}})))), {a0[53:20], {11{~a0[16]}}}}; if ((a0[68:60] < a0[36:28])) w0 = 70'(a1); end
  logic [32:0] w1; assign w1 = 33'(a0 >> 56);
  logic [69:0] w2; assign w2 = (70'(w1) >> 24);
  logic signed [0:0] w3; always_comb begin w3 = ~w2[22]; if (!w2[13]) w3 = (a3[2:2] >> 0); end
  logic [32:0] w4; always_comb begin w4 = (w0[42:10] & (~{33{!a2[7]}})); if (!w2[24]) w4 = 33'((w1) * 1); end
  logic [32:0] w5; always_comb begin w5 = a0[37:5]; if (~w4[22]) w5 = ((~w1[29] ? a0[24] : ((w1[31:1] == 31'd628658339) == (~|1'(a1 >> 62)))) ? 33'h1bde2fa2 : {33{a0[37]}}); end
  logic [0:0] w6; assign w6 = (w2[67] ^ (w3[0:0] == ~1'd1));
  logic [32:0] w7; always_ff @(posedge clk) w7 <= (((~w1[0] ? (w5[32:0] | ~33'd1) : (w1[32:0] & 33'(a2))) - (~w4[32:0])) - {33{!a2[13]}});
  logic [4:0] w8; always_comb begin w8 = ((({w2[42:41], 3'(w4 >> 8)} >> 6) >> 2) ^ 5'(w6)); if (~w3[0]) w8 = (5'(w7 >> 22) >> 1); end
  logic signed [0:0] w9; assign w9 = a1[35];
  logic signed [63:0] w10; assign w10 = {((a0[63:3] ^ (61'(w7) << 6)) - (61'(w6) << 2'(w6))), w2[64:62]};
  logic [1:0] w11; assign w11 = w10[49:48];
  assign ow0 = w0, ow1 = w1, ow5 = w5, ow6 = w6, ow7 = w7, ow8 = w8, ow10 = w10, ow11 = w11;
endmodule
