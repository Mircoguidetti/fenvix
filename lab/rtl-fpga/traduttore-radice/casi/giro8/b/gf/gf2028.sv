module gf2028(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [31:0] q1, output reg [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [10:0] x, input signed [2:0] y); reg [8:0] t; t = (8 ? f ^~  d
      :  k	<  a) %  8; begin if (h[29:29]) begin begin if (k[14:4] >  (a <  16'd33967 ? $signed(h) :  h)) begin t *= $signed(| 9'(k)); casez (c[1:0]) 2'd3: begin t =  {3'(h[25] >>  0), 5'(h[31:26] <<< 
a)} >  (~& b ^ d << 
      7); t <<= (y[2:2]
      != 	h) +  (& x >>  8); end 2'b?1: begin t =  (x ^~  k &&  (y ? 10:  t)) -  |
      g; t |= (20
^  8 <<  1)	===  (s3 ===  PI*  x[8:5]); end 2'b00: begin t =  (^ g[3]  ^  g >=  f) -  (d ? 3'b110 :  ! g[d[2:0] +: 2]); t =
       b; end 2'b?0: begin t += x &&  (b &&  y >= 	d); end default: begin t -= f ^  | 'h5bc3818a; t <<<= g; end endcase end else begin begin if (! $unsigned($signed(k))) begin t[1:1] =  g
>>>  t[8:7]; t =  b > e /  7; end else begin t >>>= x; t =  d[3]; end end begin t =  h[31:29] <<<  9 ? k :  e + h >=  /* x */ a; t =  {k, 9'(s3[0])} -  {PU}; t[d[1:0] +: 4] =  (k !=   {4{e}}) <<  4; end end end end end if (| (~^ a ~^  h[g[4:0]])) return (t ? $unsigned(t) :  y[1]) != 
(g & 	t ? ~^ a :  t[6:2] -  8'b11000110); return t; endfunction
  function automatic signed [3:0] f1(input [7:0] x, input signed [2:0] y); reg [8:0] t; t = 8 |  h; t[8:7] =  ~ (a ^~  b |  a); f1 = y >=  g; endfunction
  always @(posedge clk) begin : b0 automatic logic [32:0] t0_0 = $signed(d); t0_0[17] =  c[2:2] &  g; t0_0[19:12] =  h &  (h /* x */ ||  h) >>  7; casex (c) 1: begin begin if ({3{c}}) begin casex (d[7:5]) 0: begin t0_0[14] =   a // y + z
  ~^  // y + z
  (d[s3 +: 1] ? f :  t0_0[27:10]) -  c; t0_0 =
       - $unsigned(14) %   8; end 1: begin t0_0[c[1:0] +: 1] =  byte'(t0_0 +  b) ? 33'd1897687908 :  d >>  1; t0_0[27] =  $unsigned((20 && k)
      ^  '0); end default: begin t0_0 =
 e &  s3[2:2]; t0_0[0] =  d[s3 +: 2]; end endcase end else begin t0_0 =  {PU, s3} *  (f & 	d[3:3] ==  a); begin if (t0_0) begin t0_0 =
       {d} <=  b; t0_0 =   - h[d[4:0]] ===  16; end end end end begin if ((c
===  h[22:14]) <<   t0_0) begin t0_0[6] += ^ k; begin if (k >>>  9 ^~  (c <<<  9 ? f :  $signed(h))) begin t0_0 =  $signed($unsigned(- a)); t0_0 *= (a ^~  8'shb3)	-  t5'(d) | {PS, PU, 1'(f)}; end else begin t0_0[17:7] >>= | a; t0_0 &= ~& a; end end end else begin t0_0[5] *= ~ // y + z
  d[d[2:0] +: 3]; casex (c) default ; 4'b?1?x: begin t0_0[22:8] =  f0($unsigned(f) !=  // y + z
  b >>  8, e[0] *  g // y + z
  + 
g); t0_0[c[1:0] +: 4] =
 s3; end endcase end end end 4'b0x?1: begin casez (s3) 3'b101: begin begin if (s3[0:0] ==  s3 >>  0 ? 5'b1101 /* x */ ? f[4:0] !=   g :  'h1c :  $unsigned(s3)) begin t0_0[d[1:0] +: 3] =  h; t0_0 = /* x */  5'b1 >>>  9; end else begin t0_0 =  ~^ t0_0
? s3[2:2] :  {a}; end end begin t0_0[14] =  d >>  6; t0_0[d[1:0] +: 2] =  {s3} // y + z
  >  5'sh1e <<<  0 &  d[c[2:0]]; t0_0 =  9'(a ? e[2:0] >  h :  12); end end 3'b?11: begin begin if ({g, PU, d}) begin t0_0[32:9] >>>= {k}; end end case (e[1:0] + 1) 2: begin t0_0 -= $signed(b !=  'hde); t0_0 =  $unsigned(t0_0) <<<  1 |  d[5:4] <  k <  k; end 1: begin t0_0 =  {PS, e}; end default: begin t0_0 ^= e[s3]; end endcase end 3'b?0?: begin begin if ($unsigned(& (f[a +: 3] <<<  7))) begin t0_0[28:22] =  {3{8'(k)}} * 
      ((k &&  c) |  b >=  k[7]); t0_0 =   $signed(c); end else begin t0_0 =  ~& b; end end end default: begin case (d[7:5]) 0: begin t0_0[20:13] =  k /  4; t0_0[26] =  d |  t5'(k[d[2:0] +: 1] ^~  t0_0[1]); end default ; endcase end endcase begin if (b // y + z
  >>>  7 !=  (h && 
e ^ 
      h[13])) begin t0_0 >>>= $signed(f); end else begin t0_0[30] =  20'(a); end end end 4'b1?0?: begin begin if ((s3	&  c &  d) >>> 
      2) begin begin if ((a  <=  c[3:3]) /  4'sd5 -  g) begin t0_0[25:23] >>= c[1:0] &&  k[37:36]; t0_0[d[1:0] +: 3] <<<= f[d[2:0] +: 1]; end else begin t0_0[23:13] <<= a; t0_0 =  ^ (4 ? f[d[2:0] +: 4] <=  c[1:1] :  ~& 8'she1); end end begin if ({g[13:11]}) begin t0_0 &= c[3:3] *  e /  1 ? a ? g +  e
:  b === a
      :  (g ||  15) <<< 
t0_0[27:24] -  c[2:2]; end else begin t0_0 |= e &&  b >=  f[2]; end end end end begin t0_0 -= ^ b; casex (c[1:0]) 2'b??: begin t0_0[30] <<<= d; t0_0 >>>= t0_0[d[2:0] +: 1] < 
b <<  8 &&  g |  f; end 3'd1, 0: begin t0_0[d[1:0] +: 2] =  ~^ h[19:0] ? c ? g ^~  11 : /* x */  f :
       f; end 2'b01: begin t0_0 =  d; t0_0[10] = /* x */  ~& (c >  e &   t0_0 >>  1); end 3'd6, 3: begin t0_0[c[1:0] +: 1] =  f0(a >>>  2 &&  t0_0, PN +  // y + z
  s3); t0_0[4] =  t0_0 |  ! d; end endcase end end default ; endcase q0 <= t0_0[22:2] ; end
  logic signed [47:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 28; else r1[4] <=  (k ? a :  f[1:1]) %  // y + z
  3'sd2 *  f;
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic signed [11:0] t2_0 = b <  (b
>=  & s3); casex (s3) 3'b?10: begin begin if (c >>  6) begin t2_0 =  9'd464
      +  (a <=  t2_0) &&  {b, t2_0} >=  f[0]; begin if (r1[27:8]) begin t2_0 =  (g |  d) >>  7 ? ^ /* x */ (PI ||  k[36:33]) :  (r1[43:36] >  'h3e) >>>  7; t2_0[2:1] += (a	? d :  c) <=  (f &&  s3); end else begin t2_0 =  |  s3 >>  7 ? k ? 2 >>  h : b:  & 'ha2; end end end else begin t2_0 =  g[c] -  (d[5] ||  c[1:0]) -  (r1 &  d) *  (5'd2 /* x */ ||  18); t2_0 =  {2{d[5:5]}}; end end t2_0[6:3] =  s3 // y + z
  -  3'b11 !=  d[5:0] <=  k[4]; end 3'b??1: begin t2_0[c[1:0] +: 1] -= ~| d; end default ; endcase t2_0 += {1{f}}; t2_0[3:1] =  ~&(a ? b :  f) >=  ~ (^ d); t2_0 |= {PU, 3'(k)} /  2; q2 <= f0(t2_0[a +: 3] ==  5'sh14, a -  (c!=  a)) ; end
  reg signed [31:0] m3 [0:7]; always @(posedge clk) begin m3[c[2:0]] <= 'h6 *  b ? r1[d[2:0] +: 2] :  (e[d[2:0] +: 3] ^~  f[8:0])
==  (h ^  f); q3 <= m3[h[2:0]] >>> 1; end
endmodule
