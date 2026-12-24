module gf1162(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [12:0] q1, output reg [7:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input signed [2:0] y); reg signed [8:0] t; t = e ? {PS} :  'h4 ^~  h; t ^= y - 
      h[28:27]; begin if (h ^~  (d ? b:  y[2:1]) ? s3[2:1] >>>  0 :  a) begin casex ({a, b}) 2'b1x: begin t =  g; t[4:3] = {x, 3'(s3[2:2] ||  h)} ^  f[7:4]; end default: begin begin t[d[1:0] +: 4] =  33'b100101101101001011010110101000000 ===  {k, k}; t =  (f[0:0] <=  c) -  s3[2:0]; end t =   ~^ x	!=  $unsigned(d[7:7] *  b); end endcase t =  x; end else begin begin if ({PU, 7'(s3[2] <<  9)}) begin t <<<= x; case (e[1:0] + 1) 1: begin t[7:0] =	 'h79a6c53; end 0: begin t -= {y, x, 8'(x)}; t -= ~| (|
g) -  (s3 <=  /* x */ 'h1 !=  // y + z
  s3); end 2: begin t[7:7] >>>= s3 &&  e[c +: 4]; t =  {g} ~^  (18 ==  s3)  +  a %  7; end 1: begin t <<<= x; end default: begin t[c[1:0] +: 2] = // y + z
   (t &&  9'd475)
|  y -  g[d[3:0]]	? y :  h[31:17]; end endcase end end end end t += (3'sh4 |  t[6:4]	>  t) <  x[0]; f0 = ~| ('he8 *  d[4:2]) >>>  $signed(h); endfunction
  bit signed [9:0] w0; always @(*) begin w0 = (5 &  d[4]) !=  c; w0 = (h ? f ^~  k :  ! d) |  g &  /* x */ 8'sh11; end
  always @(posedge clk) q0 <= w0;
  always @(posedge clk) begin : b1 automatic logic [15:0] t1_0 = (d[s3] <<  8 ? - a :
       PS ^  h) <  g>>  /* x */ 8; automatic logic [47:0] t1_1 = $signed(^ h >=  d); t1_0 <<<= $signed(18); case (s3) -2: begin begin if (~| e[7:7] <<  1 >  w0[9:9]) begin t1_1[c[1:0] +: 4] =  {c[c[1:0]]}; end else begin begin t1_1 =  {4'(w0 ~^  g[d[2:0] +: 2]), 9'({3{8'(d)}}), c} >>>  6; end end end t1_0 = // y + z
   t1_0
      *  d <  k[c +: 1]; end default: begin t1_1[22] ^= int'(+ k[39:13]); end endcase begin if (a) begin t1_0 <<<= t1_0; t1_1[d[1:0] +: 3] =  (t1_1 ? 17 : /* x */  f0(h[d[2:0] +: 3], e)) |  a; end else begin casex (d[7:5]) 3'b1x0: begin case (d[7:5]) 3: begin t1_0[d[1:0] +: 2] =  (e &&  4'sh9) *  (b ? c
:  f > t1_0[d[2:0] +: 3]); t1_0 =  w0; end 3: begin t1_1 >>>= k<<  h /* x */ ^~  ~^ (| t1_0); t1_0 =  {h, t1_1} ? 5'shf ^~  h[c +: 3] !=  k :  s3; end -3: begin t1_0 &= h >> 	3; end 3'd3: begin t1_0 |= (d
&&  w0
      ? 4'b11 :  14) >>>  d; end endcase t1_1[42:1] &= {9'(t1_0 + 
      h), g, h} &  e >> 	g; end 3'bx0?: begin begin if ({k}) begin t1_0 >>= ~^
      (| (b !=  // y + z
  g[14])); end end end 3'b1x0: begin t1_1[17] <<<= t1_1[45:39] >>>  1; casez (c[1:0]) 2'b00: begin t1_1[8] >>>= t5'(| w0[1] >>  5); end -1: begin t1_0 += {9'(f)}
<<  2; t1_1 =  {3{t1_1}} *  // y + z
  h<=  ('1 &  e ~^  4'(t1_0[7:4])); end endcase end default ; endcase end end q1 <= PI
%  5 ? e[7:4] :  t1_1[38:30] ~^  h ; end
  logic [15:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1; else case (s3) default: begin r2 <=  k; end 4'd12, 1: begin r2 <=  (c ||  b) <<<  8'b10100101 +  a ? 7 :  int'(c); end 3'd2: begin r2[1] <=  (h[23] ==  (f ^  a)) -  ({s3, g, b}	^  e); r2[15:7] <=  ~| s3 /  3'sd2 <  $unsigned(f); end endcase
  always @(posedge clk) q2 <= r2;
  logic signed [30:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PU; else begin if (f *  + 8'd247) begin r3[27:27] <=	 d *  b %  1 +  /* x */ (w0 %  1 ===  9'(s3[0:0])); end else begin begin if (d <  k[33] ==  'h2 /* x */ ^  e[7] -  r2[11]) begin begin r3 <=
 f0((r2 &  f) -  k *  a, unsigned'(h)); r3 <=  {f[12:12], PS, g[11:8]}; end end end casez (c[1:0]) 2'b11: begin begin r3[27:10] <=  5'd17; r3 <=  9'(PS ~^  b ||  d[1] ===  b); end end 2'b?0: begin r3[d[1:0] +: 4] <=   (e <=  d) +  h[30:27] +  f; end 2'b00: begin begin r3 <=  (k ~^  b) >=  // y + z
  ~| a ~^  byte'('h29); end case (c[1:0]) 2'd1: begin r3 <=  + (- c) &  $signed(h % 
      16); r3[29:24] <=
 s3 >>  4 &  + h; end 3'd6, 2: begin r3 <=  9'(1'b0); r3[13] <=	 & k[31:17]; end 2'd3: begin r3[24] <=  (33'b1000101100000000111101100011011 ? d :  a) <  d <  c; end default: begin r3 <=  {10'({r2})}; r3 <=  c
      |  {PS} ||  (g
&&  h[g[4:0]]) ~^ 
      e; end endcase end 2'b11: begin case ({a, b}) default: begin r3[29] <=  -(b /* x */ ? r2:  16'b111100111110100); r3 <=  f0(e, !  unsigned'(d)); end 7: begin r3 <=  ! s3; r3[13] <=  r2; end 4: begin r3[d[1:0] +: 1] <=  'h6cfa491b %  5'd9; end 4: begin r3 <=
       c >> 	(w0
      >  d >>  4); end endcase end default: begin begin if ({8'({a, 5'('h24e9f315 >   s3), 9'(s3)}), a, PS}) begin r3[19] <=  h; end end r3 <=
       ~ (f /  4'sd5); end endcase end end
  always @(posedge clk) q3 <= r3;
endmodule
