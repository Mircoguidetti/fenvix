module gf1120(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg [31:0] q1, output reg signed [12:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [10:0] x, input signed [7:0] y); reg [15:0] t; t = f >>  PS; begin casez ({a, b}) 2'b01: begin t[13:12] <<<= s3; end default ; endcase end begin if (a) begin casez (s3) 3'd0: begin t[10] &= h // y + z
  ? 4'(^ /* x */ a) : /* x */  b; end 3'b1??: begin t = /* x */  g[10:8] >=  b &  20'(6 ? x /* x */ :  b); casez (s3) default ; 3'b1?1: begin t =  g / 
      4; t =  | e; end 4'd10, 3: begin t[10:10] = b %  5'd9 ||  b; t[7:4] &= ~ (h >>  3); end 3'b110: begin t[15:15] |= h ^  x[s3 +: 4]; end endcase end 3'd2: begin begin if ((f <<  1) - 	16'b1101000110011000) begin t =  c; t =  c; end end t -= e <<  k === x ? y ||  t >  f[a +: 4] :  k; end 3'd1: begin case (e[1:0] + 1) 3: begin t *= ~& x[4:3] <<<  7; end default: begin t =  $unsigned(int'(s3)); t |= $signed(f[12:12])
      >=  h[a +: 1]; end endcase end default: begin case (e[1:0] + 1) 0: begin t <<= (y -  x ||  ! c[c[1:0]]) ~^   {k}; end 2: begin t[9] =  ~& (~|  PI // y + z
  > 	a); t[2] >>= - t; end default: begin t[11:7] =  ^ (d <<<  6  ? 2'sh1 >>  0 :  s3); end endcase end endcase case (e[1:0] + 1) 3: begin case (c) 4'd0: begin t[c[1:0] +: 4] =  {3'(4'sh6 <  e)}; end endcase t >>>= s3 >   g
==  s3 !=  h /  4'sd5; end 3: begin casex (c) 5'd30, 3: begin t[1:1] <<= e +  (g[9] ? h :  5'sh10) == 
d[7:6]; t[10:4] =
 t[8]; end 7: begin t ^= x &&  (PN ===  g &&  10); end default ; endcase begin if (s3  >>>  (d // y + z
  <<  2)) begin t[13:11] *= ~| s3; t >>>= ~| (t[c] >=  x |  9); end else begin t -= y ==  d ? s3 /  4'sd5	:  h; end end end 4: begin t -= ^ g; t =  {f, a} &&  (b ||  a) ==  e >>  h; end default: begin t =  b ? c /  3'sd2 : // y + z
   e; t =  d[2]	===  (5'd13 ^  b); end endcase end else begin case (c) -2: begin t =   (e >>  3'd5) +  a; t >>>= - g[15:9] % 4'sd5; end 0: begin begin if (& (t /  4'sd5)) begin t[14:11] =  f; end end end default: begin t =  a ^~  PI; end endcase end end f0 = 9'(a); endfunction
  function automatic signed [7:0] f1(input [10:0] x, input signed [7:0] y); reg signed [4:0] t; t = (y
| 
a) /  4; begin begin if (4'd13 ? 16'd17196 :  ! (t ^  x)) begin t *= (b	|  k) !=  c ? (e // y + z
  >  16'shffd4) *  y[2] :  x; end else begin t =  $signed(t) ==  b; begin if (s3[2:2]) begin t =  t; t >>= int'(1'd1 %  3); end else begin t =  16'd6587 >=  ({4{e}} !=  1'b1); end end end end t =  int'(g[14:6]); end casez (c) default: begin t[3:2] =  $unsigned(e +  // y + z
  b); begin begin if ((h /  16 |  /* x */ ! k) <=  2'd2) begin t ^= (5'b10101 || 
      d ? e :  k ? f[12:7] :  f[a +: 1]) ^~  /* x */ b /  1; end else begin t -= b !=  unsigned'(k); t[3:2] =  h +   k <<  6 !=   ((a &&  e)	==  /* x */ x); end end end end 4'b11?0: begin t = /* x */  t ? e *  c:
       y[c[2:0]]; case (c) -1: begin t[1:0] >>= ~^ s3 !=  a; begin if (int'(13) &&  c) begin t[3:2] =  | t; t[4:4] =  a; end end end 5'd19, 0: begin begin if ((x ? s3 :  b) >  x <<  8) begin t[0:0] ^= k -  (f >>>  6); t ^= g; end else begin t =  (c &&  b) *  (& h[19:17] <<  6); end end end -2: begin begin if (c) begin t[0] |= (d ? g :  g)	? 1'd0 :  f[9:9]; t =  s3[2:2] <<<  3 <=  (d >>>  3) -  a; end end begin if ({PU, y[c[2:0]], b} >>  5 |  (g  ^  33'd6478812592) +  ~^ d) begin t =  ^ (f[7:2] >=  // y + z
  9'sh1b5 /* x */ ~^  b); t =
       $signed(b) !=  (e /  /* x */ 4'sd5 ^  (k ? g :  PI)); end end end default: begin begin if ($signed(b)) begin t =  {PS, PS} ^~  k; t[2] <<<= ('h706c6e29	^~ 
5'd14) >>  5 ==  (4'b1111 ? b <  e :  y |  b); end end end endcase end 4'b01?1: begin begin if (s3[1:1]) begin t =  f - f
      +  (x ||  e[7:6]); end else begin t =  (a >>  32'shbf17c221 |  x) +  (~& t[1:1] && 
      f	+  t); t <<= b <  a >  (& d /* x */ ^ x != d); end end t =  ~b ? g /  5 >=  t :  b %  4; end 5'd10, 3: begin t[3:0] =  g ^~  x; end endcase t |= {c}; f1 = c ? h:  k; endfunction
  reg [7:0] m0 [0:7]; always @(posedge clk) begin m0[c[2:0]] <= 9'(k /* x */ <  d); q0 <= m0[c[2:0]] ; end
  logic [30:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 69; else r1 <=  (b ===  s3) <<<  4 ===  c;
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic signed [11:0] t2_0 = $signed(e); automatic logic signed [2:0] t2_1 = a <  | a; automatic logic signed [47:0] t2_2 = ~^(4'(a) /* x */ -  a); t2_2 =
 b; t2_2 =  k[39:38]; q2 <= ! r1 // y + z
  &  f1(e ? f :  f, 32'shf331f936 <<<  'h59) ; end
  reg signed [2:0] r3;
  always @(posedge clk) begin casez (e[1:0] + 1) 2: begin r3 <=  g[d[3:0]] ? {PU, PU}:  c; end 4: begin r3[2:2] <=  a %  4; casex (d[7:5]) 5: begin case (d[7:5]) 4'd9, 0: begin r3 <=  (b  ^~   c) <=  {4{PU}}; r3 <=  (g ^~  (s3
      ? a :
 r1[7])) >>  (k
^~  g); end endcase end -1: begin begin if ((s3 !=  f[1] ? ~| h :  d) <<  (c[2:2] <=  s3)) begin r3 <=  g ? 8'b10100001 *  h[d[2:0] +: 4] :  g; r3[2:2] <=  {2{r1}}; end else begin r3 <=  $unsigned({a}); r3[2:0] <=  t5'(h ~^  h /  5'd9); end end end 6: begin r3 <=  $signed(s3 -   h) ? b *  (d ||  /* x */ g):  d; end 3'b?1?: begin r3 <=  f >=  b <=  5; r3 <=  d[s3] ? e :  g ? e[5:0] :  g  <<< 
0; end default ; endcase end 3: begin begin if ($unsigned({1{PS}})) begin r3 <=  r1[27:11]	? 20'(b) :  (c[3:3] >> 
      6) -  f; begin if ((g <<  a) %  /* x */ 8) begin r3[0] <=  a +  f[8]&&  s3[0:0]  ||  r1; end else begin r3[2:1] <=  (r1 ? g :  f) *  (h[g[4:0]] >>>  a) > 	(g ^  /* x */ r1); r3 <=  k[d[2:0] +: 1] |  9'd389 ~^  k[35:26] <  4'shf; end end end else begin r3[1] <=  f1(b, c) ~^  3'b101 &&  e !=  {k[34:7]}; end end case (d[7:5]) -3: begin begin if ({PS, f} !=  (c? r1 :  r1 ==  k)) begin r3[1] <=  b; end end end default: begin r3 <=  a ~^  h[d[4:0]] ||  d[7:6]; r3[2:1] <=  ^ k[4:2]; end endcase end 2: begin begin if (({10'(16'sh266b)} &&  h[29:8])	|  // y + z
  d[s3 +: 2] /  8) begin r3[1:0] <=  ~| h; end else begin case (c) default: begin r3 <=  {4'(g[c]), g}; end -2: begin r3[0] <=  ^ ((f[c +: 2] ? h :  f) ===  f); r3 <= // y + z
   - (~& (h>>  7)); end 4'd13: begin r3 <=  h; end endcase end end end default: begin r3 <=  ~^ h[26:18] // y + z
  <  9'd191; begin r3 <=  & (k ^~  k[13]); r3 <=
       & (~^ e[s3]); r3[1:1] <=  (0 <= 	h[s3 +: 1] |  $unsigned(a)) >>  9; end end endcase q3 <= r3 + 1; end
endmodule
