//C clk=2
module ic_ex47(input clk, input [2:0] a0, input signed [62:0] a1, input [64:0] a2, input signed [30:0] a3, output [69:0] ow0, output [0:0] ow1, output [69:0] ow3, output [99:0] ow5, output [0:0] ow7, output [31:0] ow9);
  logic [69:0] w0; always_comb begin w0 = ((((70'(a0) >>> 39) >>> 7'(a2 >> 56)) & (70'(a0) ^ 70'(a3))) >> a3[1:0]); if ((a0[0] && a1[38])) w0 = 70'd524716979; end
  logic [0:0] w1; always_ff @(posedge clk) w1 <= ~w0[15];
  logic [32:0] w2; always_ff @(posedge clk) w2 <= (((w1[0:0] == w1[0:0]) ? 33'(a3) : {33{1'b1}}) | {33{(~a0[2] & w0[28])}});
  logic [69:0] w3; always_comb begin w3 = (70'((w1[0:0] == 1'd0)) & 70'd0); if ((~w0[14] | w2[28])) w3 = (70'(a0) & 70'(a0)); end
  logic signed [63:0] w4; assign w4 = w3[68:5];
  logic [99:0] w5; always_comb begin w5 = {100{1'b1}}; if (!a0[0]) w5 = 100'(w2); end
  logic [7:0] w6; always_comb begin w6 = (!a1[45] ? (~w5[89:82]) : 8'(a0)); if ((^a2[63:61])) w6 = ({2'((w1[0:0] <= 1'd1)), w3[38:33]} ^ (((~a1[30:23]) & 8'((a0[2] & ~a0[0]))) ^ {8{!w0[1]}})); end
  logic [0:0] w7; assign w7 = ((|w3[38:14]) & !a3[30]);
  logic signed [15:0] w8; assign w8 = 16'(w6);
  logic signed [31:0] w9; always_comb begin w9 = {((w0[46] ? (a3[22:12] & a2[14:4]) : (((w6[6:1] > 6'h17) | (!w5[85] ? ((w3[41] | a2[6]) ^ (~w1[0] & w3[53])) : (a2[7] != !a0[1]))) ? 11'h35d : a3[22:12])) & w0[53:43]), (((w4[53:33] - w3[56:36]) % 21'd34) << 2)}; if (((((!w7[0] && ~w5[34]) ^ (~w3[68] | w3[52])) || a1[45]) & ~a0[1])) w9 = 32'(!w6[0]); end
  assign ow0 = w0, ow1 = w1, ow3 = w3, ow5 = w5, ow7 = w7, ow9 = w9;
endmodule
