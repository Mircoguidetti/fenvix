module gf1007(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg [0:0] q1, output [12:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  bit [5:0] w0; always_comb begin w0 = 18 ? {f, g, c}:  (s3 |  d) // y + z
  >>>  (a ~^  33'b1100110111010000011100110010101); case (d[7:5]) 5: begin w0 *= PN >>>  4'(d) |  1; end -3: begin w0[0] =  h; end endcase begin if (h[18:18]) begin begin begin if (({a, 3'(h[g[4:0]])} <  g) /* x */ <<  4) begin w0 =  ~^ (h  <  s3) *  // y + z
  (e[4:3] >=  /* x */ w0); w0 =   16 ? (w0[3:1] ? s3 :  32'd1958070074) ? b :  b
:  s3; end else begin w0 =  ! s3[2:0]; end end end end else begin begin if (b <<<  2 >=  ~ (d[6:5] ^~ f)) begin begin if (s3 ? k >=  w0 &&  g[14:9] :  PS) begin w0[5:5] =  (d[0:0] ||  e[d[2:0] +: 1]) |  ~| e; end else begin w0 =
       e; w0 *= h[s3 +: 2] >>>  9 <<<  8; end end begin if (k -  b) begin w0 =  h[5:4]; end end end else begin begin w0 >>>= & (b ===  /* x */ c[3:1]) &   h; w0[4:4] =  'he97e9b; end end end begin if ((s3[1:0] ||  /* x */ h &  a) /* x */ *  (f >> 
      (k >>  /* x */ g))) begin casez (e[1:0] + 1) 0: begin w0 = (a ~^  d) >=  12; end 1: begin w0 =  (s3[0]  >  17 // y + z
  ? 6 !=  a : /* x */  s3[2]) >>>  9; end 2: begin w0[4:4] =   f[a +: 4]; w0 <<= (d[2:1] !=   h)<<  2 >=  (g[5]	<  (k[c +: 3] >= 
k[a +: 1])); end endcase casex ({a, b}) default ; 2'bxx: begin w0 *= b; end 2'bxx: begin w0 |= k |  16'd24877
>  e[d[2:0] +: 3] &  32'd1837285204 +  k; end 2'b11: begin w0 =  & $signed(w0[3:2]); end endcase end else begin w0 =  9'd146 ==  ((b ? s3 :  s3[2]) ||  /* x */ c); begin if (a) begin w0 |= h[d[4:0]] !=  /* x */ w0[5:0] &  a; end end end end end end end
  always @(posedge clk) q0 <= w0;
  always @(posedge clk) begin : b1 automatic byte t1_0 = a; begin t1_0 =  t1_0[s3 +: 2] * (s3
      +  | c); t1_0 =  a ^~  k[c +: 3]; t1_0[1] =  {e[5:5], e} <  a %  3 ==  - (! a); end casez (e[1:0] + 1) 0: begin begin if ((d? a :  h) %  4'sd5 // y + z
  ||  (t1_0[d[2:0] +: 3] ||  a <=  b)) begin t1_0 ^= ({1'(h), 12'(c)} ^  b) /* x */ <<  6; end end begin if (s3 +  g[15:6] &&  t1_0 >  b) begin casex (d[7:5]) 3'b11x: begin t1_0 =
 ~ a <<<  1; end 4'd1, 2: begin t1_0[3:3] =  s3; end endcase end else begin case ({a, b}) default: begin t1_0 <<<= f ~^  // y + z
  (f ? e :  c) ~^  f[10:5] %  4'sd5; t1_0 =  {PS, a}; end 6: begin t1_0[4] >>>= & (g[13:9] !=  g[10:0]); t1_0[d[1:0] +: 3] =  ((b &&  s3)
      ===  (e
      ===  f)) <<<  (f	? ^ k :  a); end endcase begin if (b %  4'sd5	|  (k[16] !=  // y + z
  c[2:0] ? ~| 3'd2 :  ~|	c)) begin t1_0 =  s3[2:2] ? w0 :  a >>>  5; end else begin t1_0[6:6] =  h[a +: 3]
<  16'd34558 ~^  t1_0[7:7]; end end end end end 2: begin begin if (b ^~  (w0
^  b) <<  0) begin begin if (t1_0[5:2] <<<  1) begin t1_0 =  {3'(g[d[3:0]]), h, g[13:0]} >>   4 <  // y + z
  (9'shd9 >  d >>>  4); end else begin t1_0 =   {PU} &&  w0[4:4]; end end end else begin begin if (e &&  h[15:15] ? ~&k  +  {PS} :  d[c +: 3] <<<  {e}) begin t1_0 <<= '1 !=  // y + z
  (k[15] ===  (h ? g :  w0)); end end end end end 3: begin case (c) 4'd15: begin case (e[1:0] + 1) default: begin t1_0 =  {PU, g, g[0]}; t1_0 >>= ~ (15 !=  (a |  w0)); end 4: begin t1_0 *= e; end endcase end 3: begin t1_0 <<<= {PU, c, d[d[7:5]]} <  {2{PU}}; begin if ((g ||  unsigned'(f)) ===  f >>  0) begin t1_0 >>>= ~| (d ? f :  b)  >>>  (c /* x */ >>>  h <<<  4); end else begin t1_0 <<<= ~ (g <<  5); t1_0[d[1:0] +: 1] += t1_0; end end end 5'd23, 3: begin t1_0 =
 c[3:1]; end 4'd13: begin begin if (h[30:19]) begin t1_0[7:7] >>= $unsigned($signed(e[d[2:0] +: 2] <<<  8)); end end end default: begin t1_0 |= w0	/  5; t1_0 = /* x */  12 ^~  + /* x */ h ~^  a; end endcase t1_0 =  ~ b; end default: begin t1_0 =  + (16'd24375 <<  1 << 
      w0); end endcase t1_0 |= {3{3'(w0 <<<  c)}} ==  (t5'(f) &&  w0[0] <=  s3[1]); q1 <= k[37:22] <=  h[31:31] ; end
  wire [7:0] w2 = h ? h[29:29] :  int'(f);
  assign q2 = w0 +  (k
      <  k &&  $unsigned(h[20:18]));
  logic [2:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else casez (s3) -2: begin r3 <=  h[9] ===  (c ^~  w2); begin if (k < 
      $signed(c)) begin r3 <=  & 'h7; r3 <=  {8'(b
? a :  a %  2), 5'(d * 	(b <<<  5)), c}; end end end default: begin casez (e[1:0] + 1) 0: begin r3[1:0] <=  (e <<  b ^  5) *  s3; case (e[1:0] + 1) default: begin r3 <=  d; r3 <= /* x */  (b	||  f[7]) *  /* x */ {PS, PS}; end 2: begin r3 <=
 {d, c[2:2]}; end endcase end 3: begin begin if (g[a +: 2] <<  7 <  (e ^  k)) begin r3 <=  ('h1b86077
      &  k[25:16]) <=  (f < 
h &&  w0); r3 <=	 (k ||  h) >>>  8 /* x */ ==  e <<  3; end end end 2: begin casez ({a, b}) 3'd6, 1: begin r3 <=  + d ||  (h !=  s3 ? a |  b :  k); end 2'b?1: begin r3 <=  ('h51 ? w2[3:1]	/  8 :  d) ===  (a &&  h) -   (c[3:3]
>>>  9); end 7: begin r3 <=  w2[2:0] <=  f ===  ~| (20 +  w2); end endcase end 0: begin r3 <=  signed'(c); end default: begin r3 <=  ~ k ^  c; end endcase begin if ($signed(9) * ((k == w0)	>  s3[1:1])) begin begin if (w0 >>>  w0[0:0] <<<  3 ==  a <  8'd37) begin r3 <=  $signed($signed(f)) ~^  d  >>> 7; end else begin r3 <=  c <<  0 <  h <=  9'(c[3:3]) >>  0; r3 <=  {PU, c[1:1]} ||  (g >>>  9 ? w2 :  e); end end begin r3 <=  signed'(s3[2:2]) <  (a ^   s3) ? a ||  (k ||  b) :  byte'(h) >>  7; end end else begin case (e[1:0] + 1) 4: begin r3 <=  (4'(f) ? $unsigned(k) : /* x */  s3 <  /* x */ g) <<<  (5'sh16 <  (3'sh7 <=  5'sh16)); end default: begin r3 <=	 k %  4 ~^  ~^ 4'd7; r3 <=  g; end endcase end end end endcase
  always @(posedge clk) q3 <= r3;
endmodule
