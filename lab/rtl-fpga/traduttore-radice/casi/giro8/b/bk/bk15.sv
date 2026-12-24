module bk15(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0_0, output reg [7:0] q0_1, output reg [31:0] c0, output reg [7:0] q1_0, output reg [32:0] q1_1, output reg [12:0] q2_0, output reg [32:0] q2_1);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [32:0] x0_0;
  always @(negedge clk) begin q0_1 <= x0_0; q0_0 <= + k; x0_0 =  a; x0_0[c[1:0] +: 4] =  f[a +: 1]; x0_0 =  ^ (PS ~^  a); x0_0[28:11] |= k; begin if (c) begin x0_0 =  f -  e; end else begin case (c[1:0]) 2'd0: begin x0_0 =  h >>  (h <=  {7'(h)}); x0_0 =  (b !=  g <<<  b) <<  (f >  e[1]) *  b; end -3: begin x0_0 =  x0_0; end -1: begin case (c[1:0]) default: begin x0_0[d[1:0] +: 2] =  $signed(- 1'b1 ~^  k[d[2:0] +: 4]); x0_0 ^= h ? {3{8'(b)}} :  g !=  (h ===  f); end 0: begin x0_0[27:23] =  d[s3 +: 2]; end 2'd1: begin x0_0 =  (k <=  a) *  b ~^  'h5ba13adf; x0_0 =  g; end 1: begin x0_0 =  {k, s3}; x0_0 -= 33'b10110110111000001010101010000010; end 2'd0: begin x0_0 <<<= g; end endcase end 3'd6, 2: begin x0_0 =  d +  b; end default ; endcase end end end
  integer w0; logic [32:0] wt0; always_comb begin wt0 = h >>  e[s3 +: 3] ? {c} ? k :  f :  k; w0 = a; w0[31] >>>= {g, k[37:35], 5'(h)} <<  5; begin if (~ (d -  33'd8101961756) ||  (wt0 ||  d)) begin wt0 |= & (a ? c[3] :  4'd4) ^~  h; end end end
  always @(posedge clk) c0 <= w0;
  logic [15:0] x1_0;
  reg [15:0] x1_1;
  logic signed [15:0] x1_2 = 1;
  always @(posedge clk) if (!rst_n) begin x1_0 = 0; x1_1 = 1; x1_2 = 1; q1_0 <= 0; q1_1 <= 1; end else begin x1_2 =  b *  x1_0 ? 7 :  b; begin if (~ '0) begin x1_2 <<= $signed(a); x1_0[13:12] =  {4{x1_2}}; end end x1_1 =  & a; q1_1 <= x1_2; q1_0 <= (e[s3 +: 1] <<  k ? x1_1 |  32'd2864965859 :  c[c[1:0]]) >>>  (k[1] ? x1_0[8:3] :  h); x1_0[1] =  9'sh82; end
  shortint x2_0;
  logic signed [15:0] x2_1;
  always @(posedge clk) if (!rst_n) begin x2_0 = 1; x2_1 = 1; q2_0 <= 0; q2_1 <= 1; end else begin x2_0 =  f ? wt0 +  k %  3'sd2 :  a; q2_0 <= (wt0 ~^  g[15:10]) <  b ? s3[0:0] :  x2_0; begin if (^ x2_0 -  9'sh115 >=  PS) begin x2_1 =  | $unsigned(| h); x2_0 =  $signed(wt0 ? d :  c) ^  (a %  16 |  wt0); end else begin x2_1 =  g; end end q2_1 <= x2_1; end
endmodule
