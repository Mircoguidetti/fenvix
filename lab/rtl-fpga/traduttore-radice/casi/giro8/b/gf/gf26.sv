module gf26(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [12:0] q1, output reg [31:0] q2, output reg signed [7:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input [2:0] y); reg [15:0] t; t = e >>>  7 |  + f; t =  2'sh0 <<  7 !=  // y + z
  $signed({t, e, c}) ? ~ (5'd10 <<  d[0]) :  h inside {9, [5:74]}; t <<= b % 
1 ||  $unsigned(k); begin if (4'shb /* x */ ? {5'(k), a, s3[0:0]} :  a <  (f >>  8 ===  c[3:2])) begin begin if (c %  4) begin t[1:0] =  ~^ g; begin if (~ (~& (d ~^  k)) || 
      5'd19 -  (8'sh2f >>>  9
      >>>  k)) begin t =  y ===  (d <  c |  g); end else begin t[10] =  {PU, b, g}; t += {a, k, f[8]} %  4; end end end else begin begin if ($unsigned(h[c +: 4] %  a)) begin t =  s3 !=  + (c[c[1:0]] >>  4); t =  signed'((x[5:4] /* x */ ||  x) *  (s3 <<<  4) |  {f} -  8); end else begin t =  ($unsigned(h) <  PU &  ($unsigned(f[10:6]) ? f :  e)) >>>  3; t =  f <=  1'd1 |  {1{s3}} >  (x[5:4] inside {9, [5:36]}); end end end end case (s3) 3'd1: begin t[14:3] *= (x %  3 <<  7 /* x */ ? 'h4b :  y <<< x[4] ~^  8'd161) %  1; begin if ({e[6:5], x}) begin t =  (19 ? c >>>  2 :
 1) %  16 ^~  b; end else begin t =  b; t[5:2] =  16'b1100101101101110 *  g[13:12] -  {x[c[2:0]]}; end end end 3'd1: begin case (c) default: begin t[6] -= ((c[3:1] ? x[s3] ^~  b :  d[s3] %  8) &&  a <  2'b0) >>  9; t |= k[38:25] <<<  7  ^   {1{h[30:26]}}; end 7: begin t[10:0] =  c <<  5 > b>>  1
      <=  (s3[1:0] ~^  h inside {1, [3:13]})	<=  ((d &  a) ==  b); end 4'd8: begin t[15:14] ^= c / 7 < ! ('h0 >  (32'shb0d5c49a |  b)); t =  unsigned'(f[12:7] ? t[12:4] <=  33'sh7c2fe9a :  c[c[1:0]] !=  k) ? d[a +: 1] >  b & 
      y inside {5, [2:30]} :  t; end 5'd6, 2: begin t[14:14] -= {f, 9'(d !=  s3), 8'(unsigned'(x[5:3]))}; end 4: begin t[c[1:0] +: 2] =  {g, PU}
>>> 1 <<<  2 &&  ~& (s3 ||  t) ^~  c[3:2] >  e; t =  (t >>>  9)	%  4; end endcase case (c[1:0])  2'd1: begin t[10:9] = // y + z
   ~& (b inside {0, [3:65]} ^  9) >>>  1; end endcase end 3'd7: begin t =  2'b0 <<< 
      7 >=  a <=  (9'sh1d2 && 	c &  x[2:2]	||  // y + z
  f); end default: begin t =  h; case (s3) default: begin t =  18; end 3'd0: begin t <<<= {s3[2:1]}; t[9:7] =  {PS, s3, e} ^  x[s3]; end 4'd3, 0: begin t =   (e | 
      s3[0]) +  (9'd108 + 
      + (d >= 
d)); t =  ~ /* x */ (f +  f ? x // y + z
  :  t ~^  f); end endcase end endcase end else begin begin if (b * (x  ? h :  t)) begin t =  ^ (d |  x); begin if ((a  >>> 
(a	? d :  d))  /  d <<<  2) begin t[15:15] =  b; end end end else begin t <<<= ~&
(s3 ? e >>  0 :  k[d[2:0] +: 2]) <<<  8; end end end end f0 = x %  2 > 
      {y[0], g}; endfunction
  reg [3:0] w0; always @(*) begin w0 = ^	s3
      +  ~| PU; begin if ((a ===  8 <<<  (k ==  w0)) /  ((32'd2439505876 ||  d) >>  3)) begin begin if (f	&&  d ^~  (s3 /* x */ >  e[4:2]) /  (g /  16)) begin case (c[1:0]) -2: begin w0 |= g[10:8] <<<  0 ||  w0 ? $unsigned(h) -  g :  e&&  c; w0[3] =  s3 ? c :  w0 ^~  ~^ w0[c[1:0]]; end 2'd1: begin w0 =  {a, f, s3}; w0[3:1] =  {b, PS, a} *  ($unsigned(b) <= f[10:7] ^~  c); end default: begin w0 =  e ? (k<=  k[d[2:0] +: 4]) <<< 	4 :  ~& (32'sh91f857f1 >>  b); w0 <<= | w0; end endcase w0 =  + (f %  3); end else begin w0 =  a - 
e[c[2:0]]; w0[0] =  c; end end end else begin casez (s3)  3'b10?: begin begin if (! (e ^  (h[s3 +: 1] // y + z
  ? h :  a)	~^  5'd30)) begin w0 -= w0; w0 =  16'd13899 ? h :  + // y + z
  (b >=  ~^ d[6:5]); end end end endcase w0 =  | (h // y + z
  <<  3 ^~  d); end end end
  always @(posedge clk) q0 <= w0;
  logic [7:0] r1;
  always @(posedge clk) begin r1[0:0] <=  3'd1; q1 <= r1 ^ d; end
  reg signed [3:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]][1:0] <= ! ({w0[c[1:0]], 10'(d), 8'(g)} ==  (c &  h[29:27]) &  k); q2 <= m2[s3] * d; end
  reg [6:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else begin r3[5] <=  $signed($unsigned(b
==  /* x */ '1) ^~  5'sh15 <  ! e[7:1]); begin if (w0) begin r3[1:1] <=  ($unsigned(b !=  d)  ? f	:  ^ (16'sh8945 /* x */ > 	r1)) +  ('h6e78735d ? g :  a +  b ? 6  :  w0); end else begin r3[6] <=  ^ (f
? h[s3 +: 3] ? d[6] :  s3 :  w0[3:3]) ===  (g && 
      e[7:7]); begin if (f0(| (f[9:8] ^  k[21:7] ^~  w0), w0)) begin r3 <=  8'sh1f ? $signed(h) :  $unsigned(r1[c[2:0]]); r3[5:1] <=  e inside {9, [0:62]}; end end end end r3 <=  (h >=  {b, 2'(k), h}) +  ~^ c[1:0]; end
  always @(posedge clk) q3 <= r3;
  always @(posedge clk) begin : b4 automatic logic [31:0] t4_0 = (r3[6:1] &  3'd7) >>  9 ===  k[27:4]; automatic logic [32:0] t4_1 = ((32'd1221828331 ~^  /* x */ k) ==  h[23:23] >  f) >=  ~| 8'b11001001 |  ~^ (b ^  PI ? r3 ^~  11 :  {r1, 8'(PS), d}); t4_0[20] <<= c +  // y + z
  12; case (d[7:5]) 4: begin t4_1 =  t4_1 +  $signed(13) <  t4_0; end 4'd4, 1: begin t4_1[23:23] <<<= ! ((d <  (r3 ===  f)) <<  0); begin if (f0($unsigned(k) <<  2, {s3, PS, PS}) &&  /* x */ signed'(r1)) begin t4_1 =  33'd4428054816; t4_0 =  int'($signed(h inside {0, [1:42]})); end end end 3'd6: begin begin if ({7'(r3 *  g), PU} ^~  (e
|  & d &&  33'd8084677267 &  t4_1)) begin begin t4_1[31:31] <<<= ~ (~& (g /* x */ ==  c) ? e[5:5] :  {5'(d >  e)}); t4_1 =  (r3 <=  b >=  (h ==  10)) -  ((h
? a :  e) -  e) ||  ~& g; t4_1 <<<= ~& 5'd1; end t4_0 =  (t4_1
      &  e) /  7 >=  14 -  t4_1; end else begin t4_0[11] <<= $signed(((e
      &&  t4_0[s3 +: 2]) ^~  a	&  g[c]) !=  2'sh3); end end case (d[7:5]) 4'd15, 0: begin case (c[1:0]) -2: begin t4_1 += h >>  3; end -1: begin t4_0 =  {s3, d}; end 6: begin t4_0 =  (r3  ? h  >>  8 :  w0) ===  {s3, d}; end -3: begin t4_1 =  signed'($unsigned(h) /  5) <=   {PU, c}; t4_0 =  r1[4]  /  16; end endcase t4_1[c[1:0] +: 1] >>= c[3:3]; end -1: begin t4_1 =  t4_0 -  0; end 3'd7: begin t4_1 =  (g inside {5, [1:50]})+  $signed($signed(20
>  /* x */ 3'sh4)); case (s3) -3: begin t4_1 =   {a, k[a +: 2], h}; t4_0[26:16] *= & $unsigned(r1[d[2:0] +: 1]  <<<  6) ^~  'h2dd35f16; end 3'd5: begin t4_0[8] =  $signed(f[a +: 4] -   4'd11); t4_1[28] =  (+ w0[c[1:0]] -  e) %  (e >  $signed(w0)); end -2: begin t4_1 = // y + z
   $signed(c[0:0]); end -2: begin t4_0 =  e; t4_1 =  (r3 inside {9, [3:16]})<<  ({PU, t4_1[32:30], 6'(r3)} ~^ t4_1 <=  a) <<  (13>>>  6 ==  $unsigned(d)); end default: begin t4_0[30:29] &= w0[c[1:0]] inside {2, [0:46]}; t4_0[31:29] &= 4'(t4_1); end endcase end -2: begin begin if ($unsigned($unsigned(t4_0 &  r3))) begin t4_1[31:24] =   int'(a); t4_0[d[1:0] +: 4] =  (b ? d :  b) ==  d? {a, g, g} /* x */ :  b; end else begin t4_1[d[1:0] +: 2] ^= g[10:10] inside {2, [3:24]}; end end end default: begin begin if (t4_1) begin t4_0[22:20] |= $unsigned('h6) >>>  f; end else begin t4_1 >>>= 9'(e[d[7:5]] !=  d) ? (f ? t4_0  :  e) >=  ((e ? b :  g[d[3:0]]) ||  a) :  a; t4_0 =  + (~^
      (b ||  k))
>>>  9; end end end endcase end 3'd1: begin t4_1 ^= a &  ^ b; end default: begin begin if (e ? ^ (r3 ? f :  w0) ^~ 
      t4_1 :  32'sh9bf926db &&  a) begin t4_0 =  ~ f[3] >>  8 ^~  a; case ({a, b})  2'd2: begin t4_1 =  (b /  1 ? e :  d[5:5] *  ! a) <<  t4_0; t4_0 =  f0(g
>  r3, d ~^  e) ^~  k; end 7: begin t4_1 = /* x */  s3 inside {3, [4:68]}; t4_1[29:24] ^= s3 ===  int'(e); end endcase end end end endcase begin t4_1[29:3] =   + c; t4_0 =  {h, s3} <=  w0; t4_0[d[1:0] +: 3] >>>= (s3 ? ~& b :  | e[s3] ==  ~^ 'h2) <<<  9; end q4 <= ! h[23:7] ; end
endmodule
