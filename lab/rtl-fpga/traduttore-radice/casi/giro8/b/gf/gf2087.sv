module gf2087(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg signed [31:0] q1, output reg [63:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [69:0] t0_0 = | /* x */ (unsigned'(h) +  (s3 &&  k)); t0_0 =  d ~^  {f[d[2:0] +: 4]}; begin begin if (h[28:12] <=  a) begin case (s3) 3'd7: begin t0_0[59] = // y + z
   $unsigned(e); end 3'd0: begin t0_0 ^= ((c &&  g[10]) >>>  d[4:1]) *  /* x */ 2; t0_0[d[1:0] +: 3] |= + (| (h +  e)); end -3: begin t0_0[69:38] =  d <<<  $unsigned(s3[1])	>>  2; t0_0 <<<= signed'(k) - 
(g[4:0] ? g
      :  a); end 4: begin t0_0[15] *= 33'sheb872bd9; end default: begin t0_0 =  k /  4'sd5 ||  k; end endcase t0_0[67:65] =  e >= c ^~  + (g[a +: 4] ===  c); end end casex (d[7:5]) 4: begin t0_0 =  PN; end 3'd2: begin t0_0[68:58] >>>= byte'(e ||  (b	|| 
g)); end -3: begin t0_0 >>>= t0_0[35:29]; end default: begin t0_0 *= d; end endcase t0_0 >>= ^ (d[d[7:5]] &&  e[2:1]); end t0_0[65] =  c; begin if ($signed(g==  c[c[1:0]])) begin t0_0 =  {PU}; begin if (a %  3) begin begin if (byte'(a /* x */ ^~  ! k)) begin t0_0[65:52] =
 t0_0 <<< 
      1; end else begin t0_0[35:18] =  t0_0 %  1; end end end end end end q0 <= h ? a :  (g ? e :  h[c +: 4])
<<  3 ; end
  always @(negedge clk) q1 <= ^	c >  14 /* x */ >  /* x */ k;
  logic [2:0] w2; always @(*) begin w2 = 4'd9
| e <<<  2; begin if ((k || 	14 // y + z
  ===  s3) %  7) begin begin begin w2 ^= ~ (s3 /  3'sd2) >=  /* x */ (a  ===  (b ? d :  e)); w2 =  h &&  /* x */ h /  8; end end end end end
  always @(posedge clk) q2 <= w2;
  always @(posedge clk) begin : b3 automatic logic signed [31:0] t3_0 = $signed('1 >>  2); automatic logic [47:0] t3_1 = ^ d ? w2 ? w2 :  c :  14 <=  (h || 	k); automatic logic signed [30:0] t3_2 = g >>  (s3 %  3 &&  a *  d[5]); t3_2[c[1:0] +: 3] =  {c, PU}  !=  k; case ({a, b}) 2'd2: begin casex ({a, b}) 2'b?1: begin t3_0 =  PN; end 2'bx1: begin t3_0 =  - (t3_1 >>>   0); end 2'b?0: begin t3_1 = f; t3_0 =  (k |  32'd150462768 ? h :  c ^~  'h66) <<<  ~ h[29:29]; end 2'b1x: begin t3_1 =  t3_2 <<  8 ^~  {3{b}}; end endcase t3_0[28:9] += | t5'(g !=  c); end 2: begin t3_2[8] *= s3[1:1] ~^  {f}; begin if ({2{f}}) begin t3_2 =  (d || PU) <<< 	g[15:10] << 
d[s3]; begin if ((t3_0 <<<  f  !=  f) <<  ~| 14) begin t3_2 =  $unsigned(a <=  $signed(b)); end else begin t3_1 =  f[a +: 4]; t3_0 =  $unsigned(& b); end end end end end -2: begin t3_1 =  (c ||  f) >>  0; end endcase begin if (d) begin begin if (h !=  $signed(8'd221)) begin begin t3_2 =  (g	? g :  c) <  c[2:1] *  /* x */ d ? 8 - a :  k >>>  b; end t3_1[9] =  | g // y + z
  -  (s3 >>>  8); end else begin t3_0 &= ~^ (f[8] <<<  1); begin if ((s3 ==  s3[1:0] >>>  3) >=  (c[c[1:0]] >=  a
<<  9)) begin t3_1 |= ! (k >=  33'd3705425649 ||  h[30:23]); end else begin t3_0[26:13] =  3; end end end end case (s3) default: begin t3_0[22:8] =  c; end -3: begin t3_1[c[1:0] +: 4] =  3'sh4; end endcase end end casez ({a, b}) 2'b?1: begin t3_1 =
 {e, PS}; t3_1[38] >>= h; end 2: begin t3_0 =  {3{s3}}	===  5'd22; end 3'd3, 3: begin t3_2 =  g !=  33'b110100010000101010000110100001 |  h; t3_1[c[1:0] +: 4] =  ~ e %  8; end default ; endcase q3 <= ($unsigned(f) ^  t3_1)
      & 
s3 ; end
endmodule
