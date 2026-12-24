module gf2048(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output signed [12:0] q1, output reg [3:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  t5 r0 = 1;
  always @(posedge clk) begin r0[3:2] <=  4'(g ? s3[2:1] : /* x */  k); q0 <= r0 + 1; end
  wire signed [2:0] w1 = &
(5'sh1 <  h[c +: 3]) ? s3 :  g[a +: 4];
  assign q1 = $signed(d) ||  f[8:2];
  logic [47:0] r2;
  always @(posedge clk) begin casex (e[1:0] + 1) 3: begin casex (c[1:0]) default: begin r2 <=
       $unsigned(h -  {s3, k[10], w1}); end 2'b01: begin r2[47] <=  f; end endcase end 4: begin r2 <=  {a, a} /* x */ %  5'd9; case (e[1:0] + 1) 0: begin r2 <=  f; end 1: begin r2[4] <=  {1{a}}; end 1: begin casex (e[1:0] + 1) 3: begin r2 <=  e <<  (f  ==  k)|  (a &&  'h4 -  b); end 2: begin r2[42:40] <=  ~& (h +  'h138a07e9) -  (s3 <<<  7); r2 <=  d ? {h, f, PS} :  a <<  (b ===  d); end 3: begin r2 <=  a > 	$signed(s3) ==  e; r2 <=  h ~^  (a &&  s3)  /   3'sd2; end default: begin r2[44:32] <=  2'd0 &  /* x */ a >  k; end endcase casex (s3) 3'bx11: begin r2 <= /* x */  (k|  8'b1000011 ? k :  e) ? k :  k ? c + 12 :	 e &&  g[13:12]; end 4'd3, 3: begin r2 <=  a>>>   6; r2[c[1:0] +: 4] <=  k[9] |  $unsigned(1'd0); end 3'b?1?: begin r2 <=  w1<  (a ===  7); end default: begin r2 <=  (w1 |  '1) // y + z
  >>>  'h9b <<<  h[d[2:0] +: 1]; r2 <=  9'(! (s3
+  h)); end endcase end 0: begin begin r2 <=  d <  g >=  ^ (a |  d); end r2[21] <= + (b || s3[2:0]) ? b :  {k, 2'(b)}; end default: begin case (s3) 3: begin r2 <=  & r0; r2 <=  $signed(g); end 0: begin r2 <=  (c ||  'h28) ~^  18; end -3: begin r2[45:45] <=  | /* x */ a %  /* x */ 2 >>  1; r2 <=  r0; end -1: begin r2 <=  g *  k ~^  c[3:0] ^~  h &  b; end default: begin r2[45:45] <=  k  !=  (k[23:13] !=  'h5); r2[18] <=  b
      -  ((r0 ? PU :  a) >=  a); end endcase end endcase end default: begin begin if (4'b1 ~^  h[s3 +: 1] ~^  w1[2:2] <<  '1 ? 4'sh0	:  3) begin r2 <=  ({9'('hca), g[9:1]} ? int'(g) :  5'b1010) ~^  // y + z
  byte'(f) ===  c <=  '1; end else begin begin if (PI) begin r2[37] <=  ((h ? b :  b) ? 0 :  k
      >=  h) +  ({PS, h, PS} ? a |  c[2:0] :  h >>  /* x */ 7); r2 <=  c; end end r2 <=  $unsigned({f, 2'(c >>  5), 9'(h)}); end end end endcase q2 <= r2 ^ d; end
  always @(negedge clk) q3 <= (d ? k!=  r2 :  a) ^~  (f ? h[31:31] // y + z
  :  e);
endmodule
