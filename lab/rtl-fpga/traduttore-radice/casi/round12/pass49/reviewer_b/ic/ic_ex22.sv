//C clk=2
module ic_ex22(input clk, input [32:0] a0, input [89:0] a1, input [62:0] a2, input [31:0] a3, output [32:0] ow1, output [0:0] ow2, output [69:0] ow6, output [7:0] ow7, output [1:0] ow8, output [63:0] ow9, output [7:0] ow11);
  logic signed [1:0] w0; always_comb begin w0 = a3[11:10]; if ((!a0[25] || (4'(a3 >> 26) == ~4'd1))) w0 = 2'(a1 >> 9); end
  logic [32:0] w1; assign w1 = ({((a2[34:10] & a2[30:6]) & (a2[55:31] >>> 7'(a1 >> 4))), 8'd1} / 33'd76);
  logic [0:0] w2; always_comb begin w2 = (a3[15:9] <= w1[14:8]); if (((a0[30] | a1[86]) | ((!a0[18] ~^ a2[55]) & w0[0]))) w2 = (w1[13:13] | (a3[8:8] + ((~1'(a1 >> 81)) ^ ((a2[40] == a2[41]) ? ~1'd0 : a1[63:63])))); end
  logic [0:0] w3; assign w3 = (w1[15] || (a3[27:4] != a2[35:12]));
  logic [0:0] w4; assign w4 = (a3[13:1] != 13'(w0));
  logic [32:0] w5; assign w5 = (33'(a3) | 33'(w4));
  logic [69:0] w6; always_ff @(posedge clk) w6 <= (70'(a0) - (~70'(a0)));
  logic [7:0] w7; assign w7 = w1[29:22];
  logic signed [1:0] w8; always_ff @(posedge clk) w8 <= (~a3[4:3]);
  logic [63:0] w9; always_comb begin w9 = {((!w2[0] ? 25'(w4) : (w1[30:6] + 25'd30888949)) & ~25'd2), 39'(w5)}; if (w7[6]) w9 = (~(64'd0 >> a2[61:60])); end
  logic [1:0] w10; assign w10 = (~2'((((!a1[1] == w0[0]) || !w9[28]) ^ (~w4[0] ? (!a2[34] ? ~w0[1] : ~w6[2]) : a3[6]))));
  logic [7:0] w11; assign w11 = a1[17:10];
  assign ow1 = w1, ow2 = w2, ow6 = w6, ow7 = w7, ow8 = w8, ow9 = w9, ow11 = w11;
endmodule
