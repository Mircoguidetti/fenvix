module gf2094(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [12:0] q1, output reg [3:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input signed [2:0] y); reg signed [8:0] t; t = k[22:14] < 	19; begin casez (c) 4'b0?11: begin casez (e[1:0] + 1) 0: begin t =  x; end 4: begin t >>= ^ (b <<  1); t[3] =  {PS, 1'(d), b} <<<  // y + z
  5; end default: begin t =  x[4]; t[d[1:0] +: 4] &= + k[c +: 2] ? ~&
a :
 int'(2); end endcase end 4'b0101: begin t <<= b * 
      b; t <<= $unsigned(k[34:30] ||  /* x */ x >  d); end 4'd5: begin case ({a, b}) 2'd1: begin t =   | a	? a :  ^ h; t =  13 > (y[0]
? a :  & 9'b111110111); end default ; endcase t =  ((h ? d :  c) ^~  f) <<  9; end 4'b0?01: begin t[8:6] =  {2{PU}}; begin if (16) begin t[8:7] =  a; t *= (y >>>  a
      ? a +  f[s3 +: 1] :  s3 ? 9 :  f[s3 +: 3])
      %  7; end end end default: begin t =  $signed(~& (h	<=  e[6:4])); begin if (! // y + z
  (f /  16 *  b)) begin t *= ~^ c[3:0] <  c ? (s3 ? 15 :  g) >>> 	0 // y + z
  :	 e; end else begin t =
 c; end end end endcase casex ({a, b}) 2'b1?: begin case (c) 4'd10: begin t[3] = // y + z
   (f[10:7] /* x */ &&  'h1 ? x :  4'd13) +  b; t -= b >>  a %  8; end default: begin t[4:4] =  & (a %  5'd9) ^  'h14; t[3:2] >>>= s3 ? | (k /  3) /* x */ :  (f &  s3)<=  {2{2'(s3)}}; end endcase casex (c[1:0]) -2: begin t[8] >>>= b >=  8 ? a :   (8 <= 
      g) %  4; t =  {h[22:8], 4'($unsigned(x)), f} >= h; end 3'd3, 1: begin t[8:3] |= ~& (h *  c); t[d[1:0] +: 3] <<<= y; end 2'b10: begin t[8:8] =  f[a +: 1] -  16'd4788 +  (f ? x :  t[8:4]) ? h :  k | 
t[s3 +: 3]; end 2'b11: begin t += (19 <<<  1 ||  h[s3 +: 4] &&  x) <<<  s3; t >>>= 2'b11; end endcase end endcase end begin case (e[1:0] + 1) 3: begin begin if ((8'shc2 ? 3'b1 :  t[5]) &&  (a ? h ^   d :  $signed(b))) begin t[d[1:0] +: 2] =  g; t =  x; end else begin t =  (b ||  s3 ~^  a) // y + z
  <=  // y + z
  e; t =  s3 <<  6; end end end 4: begin t[1] =  'h4
&  y[2:2] ||  y	>=  s3 <=  e; t <<<= ~ int'(PI); end 4: begin begin if (20'(c[0])) begin t[7:5] =  f // y + z
  +  (c[3:3] !=  y[0] ==  k); t[4:0] =  33'd4031185235; end else begin t[2:1] =  f[d[2:0] +: 1] ===  $signed(b)	===  (k ? 16'sh9304 :  c[1:0]); end end end 3: begin begin if (20) begin t =  s3 *  ('hda ? x :  s3) >>>   4; end end t &= ~|d <<  /* x */ 0; end default: begin casex (d[7:5]) 3'b??x: begin t =  g; t =  t; end 3'b10?: begin t <<<= {b, s3, h}; end default: begin t[3:1] |= $unsigned(~| 9'(g)); end endcase t =  s3  <= 
(x[4:4] !=  k ^  s3); end endcase t =  h[a +: 1]; end if ((f[11:11] ||  t[a +: 2] >  a) ===  4'b1000) return {y, 3'(k[c +: 3])}; return t; endfunction
  function automatic [9:0] f1(input signed [7:0] x, input signed [7:0] y); reg signed [15:0] t; t = b; casez ({a, b}) -1: begin casez (e[1:0] + 1) 0: begin t >>= -
g[3:0]; end 1: begin begin if (b
      &&  a) begin t[14:11] =   $unsigned(g); end else begin t &= (t <=  c[3:3]) +  g ^~  (c<=  /* x */ e ~^  f); end end end default: begin casez (e[1:0] + 1) 3: begin t[1] =  signed'(4'(b)); end 3: begin t =  $signed(h[24:24]); end 4: begin t =  b ? e :  (d /* x */ !=  h) <<  7; t =  $signed(a); end 0: begin t[1] -= b; end default: begin t =  (k ^~  f[12:8]) +  // y + z
  (k[19:2] <=  (h ? t[15:2] : /* x */  k[c +: 4])); end endcase end endcase t =  4; end 2'b1?: begin begin t |= - (~& h) ===  y[4:0] >>>  4; begin if ((t ^  b ==  s3) ==  k *  {2{e}}) begin t =  (b <<  b && 	a) ~^  y[5:0]; end else begin t[15:15] =  {s3, s3, 5'(g)} /  5 ||  x[6:4]; end end end end default: begin t[13:4] =  t[9:9]; end endcase begin if ((6 ? y[5:4] :  3 &  d) >  s3) begin t =  - c; begin if (+ /* x */ 2'b1) begin begin if (y) begin t[5] =  (x <=   h) <<  7 ||  h %  3'sd2; end end end else begin begin if (t *  d[5:2] <<  s3 ^  (d ? d :  - s3)) begin t &= $signed(g); end end end end end end f1 = ~& (g >>>  3); endfunction
  reg signed [31:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[s3][15:0] <= e; if (b) m0[s3][31:16] <= $unsigned(a &&  3) >>>  3; end q0 <= m0[c[2:0]] ; end
  always @(posedge clk) begin : b1 automatic int unsigned t1_0 = (d ? e :  c[c[1:0]]) -   a /  3'sd2 &  2'sh2	/  /* x */ 2; automatic logic signed [7:0] t1_1 = f ^  s3 >  (k >=  e); t1_0[18:17] =  h <<  // y + z
  6; casex (d[7:5]) 3'b1x1: begin t1_1[4] =  t1_0 /  3 ? h[g[4:0]]
? a :  t1_0 /  4 :  ^
t1_0; t1_0 =  ! (PN >>> 
      1'sh0 ==  (t1_1 ? h:  d)); end default: begin t1_1[3:0] += ~& b; end endcase q1 <= t1_0 +  (32'd1006368287 &&  (c ? t1_1[6:3] :  a)) ; end
  logic [30:0] r2;
  always @(posedge clk) begin begin if (f ^  (~^ d[c +: 3] ~^  3'sh4 <<<  6)) begin begin if (g <<  4) begin begin if (~^ (e /* x */ ^~  (d &&  g))) begin r2 <=  3'd1 ^~  k
< 	(h |  f); r2[26:26] <=  9 >=  a; end else begin r2 <=  ~| (s3
&  h); end end end else begin casex (s3) 3'b0x?: begin r2 <=
       $signed(a) >= 
(d[c[2:0]] ||  signed'(s3)); r2 <=  d; end 3'b00?: begin r2 <=  ({d[5:5]} ===  $unsigned(d[c[2:0]])) >>>  e; end endcase end end begin r2[c[1:0] +: 3] <=  4'b100 *  33'd6301689305 &  & (f ? d :  c); begin if (~^ (& 9'sh1f6 ? g :  e)) begin r2 <=
 | a	<  f; end else begin r2 <=  e <  (h |  h); r2 <=  PI%  5'd9 &&  13
      >  33'sh4e72899d; end end end end end q2 <= r2 + 1; end
  always @(negedge clk) q3 <= 1'sh1 *  (r2 ? g[14:5] :  r2) ===  // y + z
  (+ PI ? f[7:1] ===  c :  $unsigned(8'b0));
endmodule
