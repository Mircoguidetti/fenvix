module gf1110(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg signed [31:0] q1, output reg [31:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input [2:0] y); reg signed [8:0] t; t = s3; begin if ({PS} >> 8) begin begin if (+ 4'sh3 &  /* x */ (32'sh6d5b42bf ^~  h // y + z
  <<  9)) begin t[8:7] =  k[27:25]	? ~& h :  g[10:3]; t[8:2] =  (f ==  d) /  1; end else begin casex ({a, b}) 2'd2: begin t[6] =  x /  5'd9; end 2'b1?: begin t[d[1:0] +: 4] =  (h ? g :	 f) !=  // y + z
  h; t <<<= {a, t, t[8:8]}
      || 	g; end 2'b1?: begin t[0] =  h <=  // y + z
  (f ^  (9'b111001111 ~^  '1)); end default: begin t <<= int'(x[s3 +: 3]) ? & 5 :  1'd0; end endcase end end begin if ((k |  {12'(g[d[3:0]])})
      /  3'sd2) begin begin if (x[0]) begin t =  x[0]; t =  - {3{t}}; end end end end end else begin begin if (+ // y + z
  {1{PU}} &&  k[34:21] >=  x // y + z
  ===  // y + z
  $signed(h)) begin casez (s3) 4'd1, 1: begin t[3] =  t |  |(g ? h :  a); end default: begin t =  t[3:3] &&  17 ===  (y ~^  4'sh6); t =  a + 32'shb2044a16> 	(k <  y) !=  $signed(x[8:5]) <   g; end endcase case (c[1:0]) default ; -1: begin t[8:7] =  h ~^  ('he3 |  h[d[2:0] +: 2]) -  (g ^  a); t[8:7] =  (8'sh13 >>  t[8:7]) /  16; end 1: begin t =  t; end 2'd0: begin t ^= {2{e}} ? b %  1 !=  g :
       t <<  1 ^~   a; t[5] =  c; end endcase end end begin if (& ((e ? b :  g) <<  5)) begin casez (s3) 3'b100: begin t =  ($signed(t) ? x !=  t :  e ? b:  33'b101001011011001011010010110110111) <=  h %  4; t =
 (g &  e <=  f) /  16; end 3'b?00: begin t -= y&  d <  14 ? 10 >>>  1 :  e >>  9 >>>  c; end 3'b110: begin t =  a; end 3'b11?: begin t[8:8] =  b; t <<<= $signed(x[a +: 3] <<  0) |  g[11:9] <  4'shf ^ 
h; end default: begin t =
       signed'(~^ f); end endcase case (e[1:0] + 1) 1: begin t[2] =  (b | 	a) *  t[8:8]; t[c[1:0] +: 1] =  s3 |  d[7:6] %  5; end default: begin t[5:5] = // y + z
   {x, 12'(k)} ^~  d >>>  2 &&  c  ^~  h; t ^= s3[2:2] +  ((k ==  h) +  g %  7); end endcase end else begin begin if (13) begin t =  2 >=  y ===  (f ~^  'h5c8c34ad) %  5; end else begin t[d[1:0] +: 3] =  {7'(b	? t5'(a) :  a), 12'(d
? 2'b10 :  c[3] -  s3)}; t[d[1:0] +: 1] =  k[38:36]; end end t =
 a >>  6 ^~  g[2]  >>  3 <=  (t[6:6] !=  s3); end end end end f0 = (k ^   b) >>>  {g}; endfunction
  always @(posedge clk) begin : b0 automatic bit signed [9:0] t0_0 = f0(5, e); t0_0[4] =   + (b >  a ? 4'sha :
       f // y + z
  ? s3[1:1] :  f); begin casex ({a, b}) default: begin begin if (d) begin t0_0[c[1:0] +: 4] &= {a, PU}; t0_0[d[1:0] +: 1] += ! (14 >=  (s3[0] ^~  15)); end end t0_0[7:6] =  (g[c] &  f) >>>  - d; end 2'bx?: begin t0_0 -= h - 
      &
b ~^  // y + z
  f; casex (c) 4: begin t0_0 *= t0_0 <<<  3; t0_0 =
 h; end default: begin t0_0 =  (s3[2:2] <<<  1) /  4'sd5; end endcase end endcase casex (s3) -3: begin t0_0 = // y + z
   f0(b, g) /* x */ * b >>>  0; t0_0 =  f[11:11] <= 
2 ===  f; end 3'b?1x: begin t0_0 += h[g[4:0]]; t0_0[8:7] <<<= PN + 
~| k[s3 +: 1] <=  | d; end 3'b0x1: begin begin if (c // y + z
  ? f0(c[2] ? 4'd13 /* x */ :  a, ! g[8:8]):  {5'(e[d[2:0] +: 2])}) begin t0_0[6:5] >>>= f0(d ^~  g, {f[a +: 4]} ===  h); end else begin t0_0 =  f0((f |  a) >=  f[12:12], (g <=  5) >>  & 16'b1010101101111000); t0_0 =  (f ^~  /* x */ e)
>  (s3 ? h ||  e :  s3); end end end 3'b???: begin t0_0[5] =  e; t0_0 >>= & (10 &&  g); end default: begin case (s3) default ; 4'd2, 1: begin t0_0 -= 2'd3; end -2: begin t0_0 =  {PS}; t0_0[2] =  (h ? e :  d) >>  9 &  !  14; end 4'd3, 2: begin t0_0 =
       b <<  6 <<<  a &&  {e, PU}; t0_0 -= t0_0; end endcase end endcase begin case (e[1:0] + 1) 0: begin t0_0[7:7] =  'h0 |  e >=  a; t0_0[c[1:0] +: 3] =  ~| a >= 
b ? a &&  c[1:0] :  20'({4{k}}); end 0: begin t0_0 <<= $unsigned(b <  c[3:3]); end default: begin t0_0 >>>= ~| (e <=  k); t0_0[d[1:0] +: 3] ^= (~& h ||  /* x */ 8'b11000111) ~^  byte'(a); end endcase end end t0_0 =  ~ (k &  d); q0 <= c ==  6 ; end
  logic [30:0] r1;
  always @(posedge clk) begin begin r1[7] <=  f0((c[0] ? d[4:3] : f) | 
      b, s3); begin if (g[c]) begin r1 <=  PS
? s3 :  e; casex (e[1:0] + 1) 2: begin r1 <=  b; r1[10:5] <=  c >>  f &   (e[4] /* x */ %  1 /* x */ ^~  (e
|  b)); end endcase end end begin if (d[c +: 4] ? a :  k <<  3) begin r1 <=  20'(h)
^~  2; begin if ((f |  e) ^  h) begin r1[17:0] <=  (g ? h :  c) <<< 
      (PS && 	d); end end end else begin r1 <=  int'(20); end end end q1 <= r1 ^ d; end
  always @(posedge clk) begin : b2 automatic logic [11:0] t2_0 = ^ (g >  e[s3 +: 4] ? k ^~ 	e[2:2] :  k); automatic logic signed [0:0] t2_1 = {a}; automatic logic [69:0] t2_2 = a >>>  2; begin t2_2 =  b +  5	-  t2_0 >>  6; end t2_0 =  {h, 7'(! d[3:2]), h}; t2_2 -= - (k[8] *  b) <<<  (a &  t2_2[44]); t2_2 =   9'sh18b; q2 <= PU ; end
  reg [15:0] m3 [0:7]; always @(posedge clk) begin if (r1[21:14] %  4 <<<  (k[32:25] >= 	h ~^  {s3})) m3[g[10:8]] <= a; q3 <= m3[c[2:0]] * d; end
endmodule
