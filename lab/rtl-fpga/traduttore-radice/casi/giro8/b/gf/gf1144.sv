module gf1144(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [31:0] q1, output reg [31:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input signed [7:0] y); reg [8:0] t; t = $unsigned(t ? y[s3] :	 f); begin if (16'd4079 ||  {9'(PI
+  1'b1), 7'(y[5:5])}) begin case (c[1:0]) default: begin t <<<= y ? t[3:2] :
       k; end 6: begin t[6:1] *= (e >=  s3) -  k &  b; end -2: begin t =  b >>> 	(1'd0
? x ? s3 /* x */ :  k[c +: 4] :  f %  4'sd5); t[5:3] *= a <<<  3; end 2'd2: begin case (d[7:5]) default ; -3: begin t =  ^ y; t =	 ^ y[c[2:0]]; end endcase casez (c[1:0]) 3'd7, 0: begin t[8:0] =  20; t =   y[0:0] !=  s3 >>  a; end 2'b?0: begin t <<<= 4'sh2; end 2'b?0: begin t =  k[d[2:0] +: 2]; t >>= + (e[c[2:0]] !=  e) +  d[7:5]; end default: begin t =  h ? e[s3] <<<  (t[s3 +: 2] <<  9) :  b /* x */ > {PS, c}; t |= h	-  (y <<<  /* x */ 0); end endcase end endcase begin if ((s3 +  y)
%  3 <  k) begin t = /* x */  + g[12:3]; t[c[1:0] +: 4] =  (b %  7 ? g[14:14] :  g) ^~ 	a; end else begin t >>>= (x *  x +  c) %  /* x */ 3'sd2; end end end else begin t[7:6] <<<= 32'she2a68ddd <<<  // y + z
  'h7d6ee308 >>  1; end end begin if ((~& k &&  'hc) | - // y + z
  t[5] %  4) begin begin if (c <  s3) begin casex (s3) 3'b1?1: begin t <<= signed'(f); t &= (c ? s3 :
       c[c[1:0]]) /* x */ ^  e[s3]; end 3'd0: begin t |= 33'sh1223dcd3c; t[8:8] <<<= $unsigned('h6be27614 % 
5)	||  + h; end 3'd4: begin t >>>= - e <<  a; t =  (c <=  x) >>>  6 ^~  /* x */ e[1]; end default: begin t >>= ~& ((c ? c[c[1:0]] :  x) ||  h[a +: 1] ===  /* x */ f[7:7]); end endcase end else begin t[6:4] += (f ? e /* x */ <=  3'sh3 :  x) !=  20; t =  {3{d}}; end end t =  {PU}; end else begin t =  g; begin if (b ||  a >>  6) begin casex (c) 4'b?00x: begin t[6:1] =  x[0:0] %  3'sd2; end 4'bx?00: begin t >>>= (- /* x */ e ? e :  int'(y)) |  {h[20:10], PS}; end 4'b?10x: begin t[c[1:0] +: 4] =  {4{x}}; t =  g[15:15]
>  ~& s3; end -2: begin t =  ^ a; t += e; end endcase case (c[1:0]) default: begin t += s3 *  a	? {f, 8'(y), PS} :   t5'({e, b}); end 2'd2: begin t >>>= s3; end 0: begin t &= d[c +: 1] <<< 	3 >>>  0 ===  c[2:2] /  5; end 5: begin t >>>= t5'(d[d[7:5]]); end 3'd4, 1: begin t[0:0] =	 ^
(e <<  /* x */ 7) &&   e[4:3] *  f &  h; end endcase end else begin casex (d[7:5]) 4'd8, 0: begin t[d[1:0] +: 4] =  20'((t[a +: 4] ===  3'sh0) %  2); end default ; endcase end end end end if (- ($unsigned(PS) &&  t)) return 33'd1442704650  >>>  (c ~^  (t ^  s3[2:2])); return t; endfunction
  function automatic signed [3:0] f1(input signed [10:0] x, input [7:0] y); reg signed [4:0] t; t = x -  h; t >>= y; begin if (| k) begin t =  g; end else begin t =  {2{g}}; end end if ($unsigned(x[s3 +: 1]|  7)
? d :  s3[1] &  (g[8:1] ~^  y)) return ~| (a
      -  f); return t; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [3:0] t0_0 = (s3 !=  (d ? g[c +: 2] :  g))>  g[4] -  (h && 
      e[d[7:5]]); t0_0[2] =  k && s3 &&  (h ? k :  f[11:9]) ==  k >>  3; begin if (5'd24 >>>  0 <<  9) begin t0_0 =  9'(33'sh12695e363); t0_0 =  s3[0:0] >>  2; end else begin begin if (20 ===  (g - 
      e !=  t0_0)) begin t0_0 =  ! g; begin if (b <<  9 <=  {PS, s3[1:0], 12'(k ~^  s3)}) begin t0_0[2:2] =  f  ? k >>  s3	||  k <=  g :  4'(f); end end end end t0_0 =  ! $signed(9'd489); end end casez ({a, b}) 2'b?1: begin t0_0 =  (t0_0 >  c |  h) !=  ((f[s3 +: 3] ^  e) ==  e); t0_0 =
 k; end 2'b0?: begin case (e[1:0] + 1) 3: begin begin if (h ? 20 /  8 :  18) begin t0_0 =  f1(t0_0 >  f |  12, k ~^  g[c]); end else begin t0_0 =  11; end end end default ; endcase end default: begin begin if (k ===  (a >  t0_0[c[1:0]] ? d <<<  b :  t0_0)) begin begin if (+ d[a +: 3] /* x */ * 
g !=  e[c +: 3]) begin t0_0[3:1] &= $signed(c !=  16'she257)>>  a; end else begin t0_0 *= (d ? g[d[3:0]]	? a :  16'b11100011000000 :  g) <<<  6; end end t0_0 =  ~| (h ~^  g) ^  /* x */ ~^ g; end end t0_0 =  f ~^  c; end endcase q0 <= PS ; end
  logic [3:0] r1 = 1;
  always @(posedge clk) begin begin case (e[1:0] + 1) 3: begin case (d[7:5]) -1: begin r1[3:2] <=  c; end default: begin r1[3:1] <=  h
      ? g[9:1] :  (h ? k :  e[d[7:5]]) ^~ 
      ^ f; end endcase r1 <=  a; end 4: begin r1[2] <=  $unsigned(d !=  f) ? f0(h ==  g, b) :  d <<  7; end 4: begin begin if (c ? {2'(e)} :  e <= 4'd5 ? d[6:4]  /  1:  e <<  4) begin r1 <=  h
>>  2 <<  /* x */ 3; end else begin r1[3:3] <=  1 %  4 ? $unsigned(d) :  a
      -  a; r1 <=  e; end end r1[3:0] <=  a; end 0: begin r1[0] <=  (b
!=  /* x */ f) +  signed'(c[2:1])	<<<  | (1 ? e :  e); r1[2:2] <=  {h, d[4:0], f}; end default ; endcase r1 <=  4'(a <=  a ||  s3 &  b); end q1 <= r1 + 1; end
  always @(negedge clk) q2 <= 9'(^ r1 %  8);
  always @(posedge clk) begin : b3 automatic logic signed [0:0] t3_0 = $unsigned(s3 <<  a) <=  (4 ^  h); automatic logic signed [30:0] t3_1 = h -  (b ||  d); automatic byte unsigned t3_2 = ({5'(14), 8'(h[21:16])} |  3'b100 * 
b) ==  h; t3_0 += ! t3_0; t3_1[19:2] = // y + z
   {t3_2, h[29:2]}; q3 <= k <<  5 ; end
endmodule
