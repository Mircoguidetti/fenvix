module gf1171(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg signed [31:0] q1, output reg [7:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [3:0] x, input [7:0] y); reg [15:0] t; t = c[2:1] ^  d; casez (s3) 3'b11?: begin t[8] =  PN <  y[3:0]; t[5] =  c -  a ~^   ^
      t ? s3 *  c :  (a &&  h)	/  5'd9; end default ; endcase f0 = g /* x */ &  e[c[2:0]] |  ^ c ==  (x ? a	:  b); endfunction
  function automatic [3:0] f1(input signed [7:0] x, input [7:0] y); reg [15:0] t; t = &	b; t[4:3] =  $signed($signed(~|
c)); t |= f <<  /* x */ 5; if (g  ^~ 
y[c[2:0]]) return {10'(a // y + z
  +  (b >=  k)), PS}; return t; endfunction
  logic [31:0] r0 = 0;
  always @(posedge clk) begin r0[d[1:0] +: 3] <=  (s3 ~^  a) <<<  k[s3 +: 3]; q0 <= r0 ^ d; end
  always @(posedge clk) begin : b1 automatic integer t1_0 = d /  4; t1_0 |= 33'd1755409028 ~^  a; case (e[1:0] + 1) 2: begin casez (c[1:0]) default: begin t1_0[23:21] =  5'd19 ^  /* x */ b <<<  (h[9] <<  2); end 2'b11: begin begin if (f0(~| {d, g}, $unsigned(r0))) begin t1_0 <<<= d; end else begin t1_0 =  d[7:7] &&  t1_0[d[4:0]]; t1_0 &= f |  g + 
      k[16] ===  g[15]; end end end endcase end 1: begin t1_0 =  t1_0; t1_0 =  (r0 +  b===  {e[7:3], 2'(c), 8'(k)}) <=  s3; end 1: begin t1_0 =  f0(r0, 1 &&  f) ? s3[2:0]
:  g; end default: begin t1_0 =  a *  (t1_0 ===  c) &&  c[3:1] ^~  t1_0[g[4:0]]; begin if ({7'(f)}) begin t1_0[22:8] =  k; end end end endcase q1 <= {PU, e, e} ; end
  reg [11:0] w2; always_comb begin w2 = (k[s3 +: 1] ? b >>  e:  g) / 5'd9; casez ({a, b}) 2'b01: begin w2 =  s3 |  k >>>  0; end 2'b?0: begin begin begin if (c) begin w2 =  r0 <= (r0 <  r0) &  (k ? s3[0]
      :  d); w2[4:3] =  ~& g; end else begin w2[8:0] &= g  &&  $unsigned(g); w2 <<<= f; end end begin if (k >>>  4) begin w2 &= 3'sh6 *  32'd1106094419 /  7; w2[c[1:0] +: 3] =  | (a >  b); end else begin w2 += w2[d[2:0] +: 4] |  b
      ? b :  b >  h; end end begin w2 =  w2[11:5]; w2[11:11] =  r0 <<  3; end end w2[c[1:0] +: 2] *= 33'b100111111011101100010100000110010 >  w2; end 2'b?1: begin w2 =  e[7:1] >>  g; case (s3) default ; 4: begin w2[5] <<= $unsigned(s3) ||  b !=  w2 ||  w2; w2[5] >>= (PU <  'h17 ||  r0 && 
d) <<<  3; end endcase end endcase w2 =  {k[c +: 3]}; end
  always @(posedge clk) q2 <= w2;
  always @(posedge clk) begin : b3 automatic logic [32:0] t3_0 = k ===  r0 >>>  (b >  8'sh1b); automatic logic signed [7:0] t3_1 = a; automatic logic signed [11:0] t3_2 = w2[0] ? (b <<<  0) %  5 :  ~| d	? k[28] %  1 :  32'sha6abbddd; case (c[1:0]) 3'd0, 1: begin t3_2 <<= - (^  d); t3_0[28:21] =  {t3_0, b, 10'(4'd4 <  t3_1)}; end -2: begin t3_2 =  {4'(s3), g[5]} <  r0[28:28] >  f; end endcase casez (s3) 3'b11?: begin t3_2[0] =  | t3_0; begin t3_1 <<<= (1'b0 &&  a) <<<  9 >>  (f ===  d); t3_2[2] =  c +  f[s3 +: 1] <=  t3_1 ||  (t3_1 ? f[d[2:0] +: 4] :  t3_0[a +: 4] -  g); end end 3'b1?0: begin t3_2[c[1:0] +: 1] =  ~& 6	<=  r0 |  e; case (s3) 3'd1: begin begin t3_2[3] =  (w2 >  (h &  a)) >>>  a; end begin if (t3_0) begin t3_2 =  $unsigned($unsigned(g)) <<<  // y + z
  1; end end end 3'd1: begin t3_2 =  {r0[31:30]}; t3_1 >>>= 4'($signed($unsigned(b))); end 7: begin t3_1[2] <<= - (r0 -  f) ==  // y + z
  ({8'(k), s3} ^  e[3:0] <<  4); end default: begin begin if (~ t3_0[30:12] ? ~^ (d >>  3) :  t3_1) begin t3_0 =  k; end else begin t3_1 =  f !=  a; end end t3_2 =  ~&	s3 |   (h ? e ~^  // y + z
  k
      :  t3_2); end endcase end 3'b??0: begin begin if (10 <=  // y + z
  a) begin t3_2 += t3_2
      /  2; end else begin casex ({a, b}) -1: begin t3_0 =	 ~  t3_1[7:2] -  $signed(PU <=  r0); end 2'b00: begin t3_0[32:9] =  w2  <<<  // y + z
  7 <=  k; t3_0 |= $signed(w2) <=  b; end default: begin t3_2 ^= {4{t3_0}}; t3_2 |= t3_2; end endcase end end end default: begin begin if (t3_2) begin casez (e[1:0] + 1) 3: begin t3_1 =  s3; t3_1 =  t3_0 !=  k[a +: 4] ? a :  ~& b ~^  d[s3] >= 	5; end default: begin t3_0[23] =  $signed(t3_0); t3_0 &= t3_1 *  (e * 
g[11] <<  1); end endcase end else begin casex (e[1:0] + 1) default: begin t3_2[10:8] =  r0 *  t3_0; t3_1[1] =	 g  %  8 >=  ! (^ 8); end 3: begin t3_0 =  ^ a +  h; t3_0[29:10] =  9'(b) >=  // y + z
  ((t3_2[7:1] ? b :  k) &&  t3_2 <<<  // y + z
  7); end 2: begin t3_2[5:5] ^= t3_0[31:31] >=  ~^ t3_2[a +: 1] ^~  b /  8; t3_2 <<= + s3; end 4: begin t3_1[5:1] =   ~ (e[s3] ? e :  t3_1); end endcase end end t3_0[6] =  - t3_2[10:4] <<<  (w2  <<<  0); end endcase t3_2 *= $signed(4'(t3_0)); begin if (f &  h > k ? b :  s3) begin begin if (a <<<  9) begin begin if (b &  b ^ 
      c) begin t3_2[8:7] =  d[7:7] ===  r0[22:5]; t3_1[7:7] <<<= s3 ? w2[8:8] %  16 !=  a :  (k[34:16] ~^  t3_2) !=  $signed(f); end end case ({a, b}) -3: begin t3_0 =  'h58 |  $signed(w2); t3_0 =  (t3_1 >=  /* x */ t3_0 /  4'sd5) %  4; end 2'd1: begin t3_1 =  s3 !=  (k &  t3_0 ? a <  /* x */ r0[25:2] :
       g[15:12]); t3_1 |= b; end -1: begin t3_1 |= 5'b11000; end -2: begin t3_0 ^= f <  d[a +: 3] / 4'sd5 |  $unsigned(k[d[2:0] +: 1] ? a :  PI); end default: begin t3_1[c[1:0] +: 1] =  c; end endcase end end end end q3 <= t3_0 &&  e ^  t3_1 >=  1'sh0 ; end
endmodule
