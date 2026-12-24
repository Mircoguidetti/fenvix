module gf2003(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg [32:0] q1, output reg [31:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input signed [2:0] y); reg [8:0] t; t = ! (a -  b); begin if (f) begin begin if ($unsigned(c /* x */ & 
y ? y
&  c
      :  5'd20)) begin t =  unsigned'(4'd5  <  a) - 	(9'b101110100 ? c :  'h58ac387f); end end end else begin begin if ($unsigned(a) /  5'd9 <  (s3  < 	t)) begin t[4:1] =  h <<  3; end end begin begin if (b ===  (g ^  k[26:17])) begin t <<= g
>>>  0 // y + z
  ? & x /* x */ :
       ~ t; end end end end end if ((PN || 	a) >=  {t, 5'(s3), f}) return h /  7; return t; endfunction
  function automatic signed [9:0] f1(input signed [10:0] x, input [7:0] y); reg signed [15:0] t; t = b; begin if (a ===  s3) begin t <<= $signed('0); end else begin t =  y >  c ==  ((s3 &&  y) ==  d[c[2:0]]); t[8:3] =  t5'(e); end end case (s3) -1: begin begin case ({a, b}) -1: begin t[14:7] =  ^
t5'(a); end endcase t =  d /  5'd9; end begin t[12] >>>= k; begin if ((b <  d[a +: 4]) <<<  6) begin t &= 33'b110101001000110111101001101110001 ? a :  ~& (b ||  a); end end end end 4'd15, 1: begin t =  c ||  s3; end default: begin begin if (b <  {s3} %  8) begin begin if (h ||  (x ? a
:  32'd2704802150) <<  6) begin t =  c; t[11:2] =  g; end end t =  ~| a ? (f[12:11] &  x) >>  x[1] :   b /  /* x */ 1 ||  e; end else begin begin if ({y, d, PU} *  ((x /* x */ &  c[3:0]) >  a)) begin t =  ~& f !=  x; end else begin t[11:3] &= c &&  y[7:7] <  2'd1 ==  ~^
11; t[5:4] <<<= s3[0]; end end t =  t <  e ===  c |  (y ? h[d[4:0]]	:  f[c +: 1]); end end end endcase t[c[1:0] +: 4] &= y ^~  d ^  0
|  b *  a >>  1; if (t5'(a +  a)) return d *  c <=  y; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [7:0] t0_0 = e[c[2:0]]  <<<  1 ~^ 	~& 9  <  f; t0_0 >>= {1'(b), PU, b}; begin if (a /  4) begin begin if (b) begin t0_0 |= e ==  signed'(e); casex (s3) 3'b?10: begin t0_0[7] += (! s3 -  t0_0) / 
4'sd5; end default: begin t0_0[6:6] <<<= byte'(s3[2:2]  ? s3:  k) ~^  c[c[1:0]]; t0_0 =  (e ? d[6:3] :  e[5])
>>  9 <  a; end endcase end else begin t0_0 =  4'(b); begin if (~ (b >>>  6 <<<  1)) begin t0_0 ^= & (d /  4'sd5); end else begin t0_0[c[1:0] +: 2] <<<= 8'sh4 >>>  d; t0_0[5:2] =  {7'(& t0_0[1:0]), k, f}; end end end end begin if (~^ (s3 !=  f[c +: 4]) /  2) begin t0_0 =  f1($signed(a) %  5'd9, d); end else begin t0_0[0] =  a &&  f ? t0_0 :  (s3 // y + z
  ^  /* x */ t0_0)  &  s3; end end end else begin t0_0 =  k %  1; t0_0[5] =  1'b1 %  2; end end begin if ((f >  4 &  // y + z
  f) *  ((a |  s3) > 
e)) begin t0_0[2] =  h ===  PI -  f0(a, f); begin if (t0_0[1]
      ^ 
      e) begin begin if ({PU}) begin t0_0 =  {t0_0, d}
      >  (b ||  g); end end t0_0[d[1:0] +: 1] =  a ? ~ (e[5] ^~  // y + z
  12)	:  19 +  (d ? c[3:3] :  32'b1110111100110011000110101000); end end end else begin begin if (a *  // y + z
  a &&  4'shb << 0) begin begin if ((h[a +: 3] /* x */ ===  t0_0[7:7]) <  c) begin t0_0 =  ~& // y + z
  {k, 5'(e)}; t0_0 =  (g ? e :  b) &&  s3; end end t0_0 =  h !=  {PU}; end else begin t0_0 =  t0_0; end end end end q0 <= a ; end
  always @(negedge clk) q1 <= ~| PN;
  always @(posedge clk) begin : b2 automatic logic signed [69:0] t2_0 = g[c +: 1] ===  a; begin if (a) begin t2_0[67] += & b; end else begin casez (c[1:0])  3'd0, 0: begin t2_0[c[1:0] +: 3] =  & b ? b +  | f :  h ^  f; end 2'b?1: begin begin if ((e ? a ||  g[c +: 2] :  h
>=  g) ^~  b) begin t2_0 &= {1'(k), 2'(e[s3])}; t2_0 |= (a ||  a	<  a) >>>  8; end else begin t2_0 =  ~| // y + z
  2'b11; t2_0[35:25] |= t2_0; end end end 2'b?0: begin begin if (& (a ? t2_0 :  b)) begin t2_0 ^= (f[10:2] >>>  ^ f) +  (g <<<  8); end else begin t2_0 *= f <=  e; end end begin if (b) begin t2_0 >>>= s3; t2_0[36:20] =  ^ (! k); end else begin t2_0[69:13] = // y + z
   h[25:20]; end end end 2'b0?: begin t2_0 =  (s3[0:0] >>>  7) /  4 ^  (k ? PI :  $signed(17)); t2_0[d[1:0] +: 2] <<<= {h, g, 5'(h[d[2:0] +: 1])}; end endcase end end case (c) default: begin begin if (c) begin t2_0 ^= ((k[22:8]	~^  3'sh1)	<<  k) // y + z
  /  3; begin if (b ? h :  c &&  t2_0[64:56]) begin t2_0 =  e[d[2:0] +: 3]  ==  2'd3 ~^  $signed('h6 ^  g); t2_0 >>= e *  f; end end end else begin begin if (g[8:8] <= (g ^~  (k ? s3 :  e))) begin t2_0[c[1:0] +: 3] =  (k[39:23]
>> 
4) /  4; end else begin t2_0[27:20] =  a ? a :  t2_0; end end end end end 5'd21, 0: begin t2_0[d[1:0] +: 2] <<<= {h[27:4], h, 2'(f %  3)} +  d; end 4'd4: begin case (c[1:0]) 4: begin case (c) default: begin t2_0 <<<= PS; t2_0 >>>= t2_0 *  (t2_0^~ 	s3 ? c |  g :  g); end 5'd15, 0: begin t2_0 =  d[c[2:0]]; t2_0 =  | ((t2_0 ^  e[s3 +: 3]) <=  PI); end -1: begin t2_0 =  f ===  t2_0; end endcase begin if ({PU, k, c}) begin t2_0 &= (k[30:11] >>  a <<<  c) -  b; end end end 2'd3: begin begin if (&
      ((t2_0[27] ^  a) -  t2_0)) begin t2_0 =  g >=  k // y + z
  < 
      f %  1; t2_0 =  (a &  e) <=  a &  b; end else begin t2_0 =   a // y + z
  >>  6; t2_0[11:11] >>>= g && 
      16'sh924f ==  s3
||  ~ (b &  k); end end end default ; endcase t2_0 <<= & (e ~^  f) ===  c; end 4'd10: begin t2_0 =  (t2_0[d[2:0] +: 4] ? g[c] :  g) ~^  b; casez (e[1:0] + 1) 4: begin casez (d[7:5]) 3'd6: begin t2_0 =  12 *  (t2_0 >  'h10 <  k); t2_0 =  $signed(e); end 3'b?00: begin t2_0 =  & d; end 3'b?1?: begin t2_0 =  s3[2:2] *  (h -  g); t2_0 =  {3{PS}}; end default: begin t2_0 ^= e; end endcase begin if (~^ g) begin t2_0[d[1:0] +: 1] ^= d |  b; t2_0 =  d[5]; end else begin t2_0 =  ^
(f[c +: 1] ^  d ~^  d); t2_0[51] =  h; end end end 0: begin t2_0[34:0] *= f1(8'shf3, | f[6:0]) ===  (~| f
      ? g :  g ? k :  f); begin if (12) begin t2_0 ^= {b} >>  | 16 ==  g[6:5]; t2_0[57:52] =  ~| t2_0[9] ^~  t2_0 &&  c >>  4; end else begin t2_0[57:35] =  {PS, c}; t2_0[64:42] =  ~^ t2_0[65]	^  d; end end end 2: begin case (s3) 4'd9, 2: begin t2_0 =  b; end 5: begin t2_0 <<= + ((a <  g[15:14]) >>>  t2_0); end 6: begin t2_0 <<<= h
+  a; t2_0 =  (k[c +: 3] >=  h[31:28])+  c ~^  b; end default: begin t2_0 =  (g[11:9] <=   e &  33'b110000101100010111011110000001100 <<<  6) !=  b; t2_0[23] =  16'shb294  +  d -  b *  h; end endcase end default: begin t2_0[56:38] >>= {c} &  ^ (17 ===  h); end endcase end endcase begin if (f) begin t2_0[49:34] =  b /  2 |  a; t2_0[55:33] >>>= s3; end else begin t2_0 ^= s3 <<<  g <<  6
      !=  d  < 
{PU, PU, b}; t2_0 =  a ^  s3; end end q2 <= $unsigned(c ? b :  b *  h[21]) ; end
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = {2'(+ // y + z
  8'd142
===  a)}; automatic logic signed [15:0] t3_1 = 16; automatic logic [32:0] t3_2 = PU ^  (h[29] |  a) ? !$unsigned(f[a +: 2]):  k[s3 +: 1]; t3_2[20] += 20'(d[2]); casex (d[7:5]) 3'b1xx: begin t3_2[d[1:0] +: 4] *= h /* x */ ^~  e %  4'sd5; end default: begin casex (s3) 3'b?1x: begin case (e[1:0] + 1) 4: begin t3_0 ^= t5'(d /   4) >>  t3_0; end 0: begin t3_0[7:7] =  d; t3_2 += $unsigned(| 4'sh0); end default: begin t3_1 =  s3 >>>  2; t3_2 >>>= t3_1 /  7; end endcase end 3'bx??: begin t3_1 =  b ^  a <<<  4; t3_0 =  (t3_1[d[2:0] +: 1] &&  (d ? 2'b1 :	 d)) ^~  f0(g[9:0], h); end 3'b1?0: begin case (d[7:5]) -2: begin t3_1[6] = // y + z
   (b === 	12 ? d :  h) ? h :  ~ t3_1[10:7]; end 3'd5: begin t3_0 += c; t3_2 =  (b <<  c) - 
s3; end default: begin t3_2 =
       ({PU} <=  e) /  7; t3_2 = /* x */  (4'sh0 ? f[c +: 4]
:  s3) ==  t3_2[23:8] %  5	? 9'(^ 16'd5608) :	 t3_2; end endcase end default: begin t3_1[2] =  t3_2[a +: 3] ? f0(6, t3_0[7:6] // y + z
  && 	b) :  a; end endcase casex (s3)  3'b?1?: begin casex (c[1:0]) 2'd1: begin t3_0 =  & $unsigned(k) !=  ^ (t3_1 &  k); t3_2 =  g	===  t3_2; end default: begin t3_1[4] >>>= c; end endcase casex (s3) 3'b000: begin t3_0 -= ~| d; t3_2 -= (g ? t3_1 >=  s3 :  a) ? & (h[g[4:0]] ? f :  3'd3) :  k; end 3'b100: begin t3_0 |= ((f ? t3_0[c[2:0]]
      :  t3_2)
? 9'd31 :  s3) !=  (t3_0
&&  f0(8'b10, t3_0[5:4])); end default ; endcase end 3'b?0?: begin begin t3_2 += b; end end 3'bx?0: begin t3_2[d[1:0] +: 4] =  b -  b  ^  ~ h	||  c; t3_1 =  e +  ((f
      ? 5 :  s3) >=  (s3 ? h : a)); end endcase end endcase begin if ($unsigned(t3_0[s3] <<  h &&  s3	&  b)) begin t3_2 ^= ~& (| (~| /* x */ t3_0[2:2])); end else begin t3_2 =  ~ 16; end end q3 <= h[29:13] ; end
endmodule
