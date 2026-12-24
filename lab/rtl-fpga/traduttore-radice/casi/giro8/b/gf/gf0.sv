module gf0_c1 #(parameter N = 7, parameter signed [5:0] K = -7) (input clk, input signed [3:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y - x;
endmodule
module gf0(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output [6:0] q1, output [12:0] q2, output reg [31:0] q3, output reg signed [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input signed [7:0] y); reg signed [15:0] t; t = d <<  (x
<=  & (1'sh0 &  s3)); case ({a, b}) 2'd1: begin begin begin t[3:0] =   {4{f}}; t =  e >  4'b1011 %  1 ||  e; t =  e[c +: 2]  ||  {9'(h -  5), h[22:12]}; end begin t[4:3] =  2 ||  (g >=  11) <<<  4 |  (h ~^  g)
>>>  6; t[4:0] =  h; t =  9'shf6; end t += ($unsigned(k[26:26]) <<<  + 'h4ef9990) -  ~ (~^ t[c])	~^  (x ===  k) <<  5 <=  e; end case (c[1:0]) 4: begin t &= ! (PI ^  s3) <  '0 &&   t; end 3'd0, 1: begin t =  ~ d +  {2'(d)}; end default ; endcase end 1: begin begin if ($signed('0) <<  $signed(t &&  $signed(y[s3 +: 1]))) begin case (c) default: begin t *= ((y[7:5] &&  y[d[2:0] +: 3]) *  (x[d[2:0] +: 1] != 
      g) >=  (b <  g)) >>>  y; t =  {t[15:15]} &&  h inside {7, [2:13]}; end -2: begin t =  (~| c[3:1] ? int'(32'd324953673) :  $unsigned(32'shf35cabd2) /  g) /* x */ ===  ~^ $signed(a) <  s3; end endcase end end end 2'd1: begin begin if (! (((y |  f)  ~^  f /  3) *  y[5:4])) begin casez (d[7:5]) 3'b01?: begin t =  b &  // y + z
  {s3, a}; end 3'b11?: begin t =  e; end 3'd5: begin t =  f >>  + (c ? h :  g) ===  d <=  b; t[15:5] =  (c <=  // y + z
  y ||  y) ==  (k ? 1 ^  k :  g) ? ! 4'(e<<<  h) :  $signed(e); end default ; endcase end else begin begin t =  k >>> 	9; end end end end -3: begin casez (s3) 3'b011: begin casez (c) default ; 5'd23, 0: begin t[c[1:0] +: 2] =  t[9:6] // y + z
  ? 10 :  f[a +: 4] ? h[28:25] /* x */ :  (7 >>  1) - 	(d ? e  :  y); end 4'b0?10: begin t |= a
      &  '1 ? d :  a; end 4'b0000: begin t =  f[8] <<<  5'sh14; end 4'b011?: begin t[c[1:0] +: 1] = /* x */  $unsigned(k <<  // y + z
  0)  ? a ? - (d /* x */ *  b):  y[7:7] ? d /  t[c +: 1] :   e : /* x */  s3[1]; end endcase end 3'b1?0: begin begin t[7] ^= $unsigned({b}); t <<= {PU} ^  t[a +: 1] <  (s3 inside {9, [3:78]}); t =  d[7]; end t =  ! (& /* x */ (s3 +  t)) ^~  +
a +  (t	|  y); end 3'b11?: begin casez (d[7:5]) default: begin t = // y + z
   {k, t, PS}; end 3'b1??: begin t[15:11] =  x /  8; end -1: begin t =  k &  f[12:10]; end 3'b0?1: begin t =  (t5'({e, d}) &&  t5'(d[d[2:0] +: 2])) ==  signed'(s3 !=   e); end 3'b110: begin t[5:1] =  & s3 ? 'hf2 :
 c; end endcase t =  d[c +: 1] <<  x; end 3'b?00: begin t ^= g <  16'd21282; t[13] =  $unsigned(f >=  d <=  (h ^~  f)) ? k[38] :  a; end default: begin begin if (k>>>  5) begin t ^= (16'shc8cf
<=  {e, e, PS}) *  a; t[14] =  b inside {5, [2:23]}; end end begin if ($signed({f[c +: 3], PU})) begin t[9:6] = /* x */  x ? x ||  g ^~  32'sh5593ba7f // y + z
  <  t:  (x[c +: 2] >>  1) -  16'd6038; end else begin t =  $signed(g[15:13]  -  8'b10111001); end end end endcase end default: begin t = // y + z
   $unsigned(x) %  3; begin if (c[3:2] <<  3  ||  g[d[2:0] +: 4] inside {9, [3:11]}) begin casex (s3) 3'bx11: begin t =  4'd11 /  7 >  $unsigned(c inside {3, [3:33]}); t[9] =  PS ? 19 |  d % 	5'd26 :	 f; end 3'b10x: begin t =  d // y + z
  *  ~^ g ==  4'd15 >=  (g[c]
<<  4 ||  (c ? a :  a)); t <<= 9'('h65 >  x >>  4); end 4'd15, 2: begin t *= (f // y + z
  ? y[7:4] :  t) -  /* x */ {f[9:7], y[0]}  ~^  h >=  {f[10:10]}; t ^= x >>>  5; end endcase end else begin begin if ((t[13:9] &  2'b1) /  2) begin t |= t5'(c[3:0] ===  0) % 1; end else begin t =   $signed(k[39:36] % ! 9'b11110); end end end end end endcase f0 = x !=  & g; endfunction
  reg [69:0] r0;
  always @(posedge clk) begin casex (d[7:5]) 3'b?x0: begin r0[7] <=  s3 >>  ~ 'h6fee2d95; end 3'bx?0: begin begin if (5) begin begin if (PS <<<  5) begin r0 <=  $signed(h) &&  a; r0 <=  (a ? a :  d) <<  7; end else begin r0 <=  t5'(1'd0); end end end end end 3'b1x0: begin r0 <=  byte'(({d, b, 5'(k[23:12])}	? k >  e :  f[c +: 3]) ||  (f[a +: 4] ~^  f) -  3'sh5); r0 <=  32'b11101010100011100110101010111111	<=  f ==  ~^ (e <  k); end default: begin begin if ((b ||  (g +  4'd12 ? s3 :  2'b11)) ^  s3) begin begin if (~& (a >=  e[d[2:0] +: 4]) /* x */ ? (a ? f0(e[3], f) :  k) >>>  6 : (c[c[1:0]] ? f %  'h4 :  k[d[2:0] +: 1]) ||  g
|  g) begin r0 <=  (5'sh16 <=  b) +  ((h >>>  0) +  g[d[2:0] +: 4]) %  3; end end end else begin case (c) 5'd0, 2: begin r0 <=  + 2 +  h ? b ==  a :  2'd3; r0[51:50] <=  f ^  $unsigned(|	(g +  10)); end 4'd10: begin r0[49:9] <=  a // y + z
  ==  (| (c ^~  c[2:1]) ? s3 ? {a, PS, c[1]} :  b /* x */ :  g -  d %  2); r0 <= /* x */  {h}; end 4'd8: begin r0[38:18] <=  k[34:23]; r0 <=  int'(d inside {5, [1:57]}); end default ; endcase end end end endcase q0 <= r0 + 1; end
  gf0_c1 #(7) u1 (clk, f <  (10 >>  5 ^~ 
e[7])
!= 
(20	< 
a) %  r0+  d, f0({1{g}}, c %  3), q1[3:0], q1[6:4]);
  wire signed [35:0] w2 = $signed(c -  f >>>  4);
  assign q2 = $signed(r0)	>>>   0 ~^  a;
  reg [15:0] m3 [0:7]; always @(posedge clk) begin m3[s3][7:0] <= h; q3 <= m3[h[2:0]] ; end
  reg [69:0] r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= PS; else begin if (| r0) begin begin r4[d[1:0] +: 2] <=  s3 +  1 <  {f, f[12:11]}; end casez (e[1:0] + 1) 3: begin begin r4[59:13] <=  (k ~^  17 ==  r0[22:8]) <<<  8; r4[40] <=  (f0(k, k) ==  (w2 ? a :  16'sh5f68)
      ? f0(c, b) ^~  9'sh96 +  k[14] :  c
>>>  k) ? w2 ||  g :  w2
? r0 :  f[12:11] >>  6; end end 0: begin r4 <=  w2[s3 +: 3]; end 0: begin r4 <=  (2'd1 !=  a) >= 
k[27:12] +  (d ^  /* x */ s3)  >  (g %  16 *  9'sh16a ? {a, s3} :  33'sh1d342c8ca); end 3: begin r4 <=  (k[9]
? k[9]
      &  h :  c) ^~  {b, e} << 8; end endcase end else begin begin r4 <=  & (h[d[4:0]] ? h * 
(r0	>  g[c]) :   f0(c >  16'd7769, - w2)); begin if (~^ (s3	>  r0 ? $unsigned(w2) :  (1'd1	? r0 :  k) ^~  (r0[c +: 1] ||  b))) begin r4[45:37] <=  c <=  a; end else begin r4[38] <=  {c, d, 5'(f[a +: 2])} ? byte'(b>>  (e[4] ^~  d)) :	 d %  3'b111; r4 <=  h[30:29]; end end r4 <=  d; end begin if (e %  8 >>  6 !=  e) begin r4[69:66] <=  f >=  & $unsigned(e); begin if (~& ($unsigned({c, f}) *  (h ==  f	^ 
d))) begin r4 <=  ~ (h /  5 ? e ? h[d[4:0]] /* x */ :  a :  w2) ? f :  e; end else begin r4 <=  {g[15:0], k[24:24]} <=  {PS}  ? w2 % 
32'd725966701 :  k; r4 <=  {a, 5'(! h[s3 +: 1])}; end end end end end end
  always @(posedge clk) q4 <= r4;
endmodule
