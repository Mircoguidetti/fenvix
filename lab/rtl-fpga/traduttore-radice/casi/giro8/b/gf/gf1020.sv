module gf1020(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output signed [3:0] q1, output reg signed [12:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input [7:0] y); reg [8:0] t; t = ~^ g; case (d[7:5]) 3'd2: begin begin if ($signed(h)
      %  /* x */ 3) begin casex (d[7:5]) 3'b0?1: begin t[5:3] <<= y >>>  b < a; t =  a >> 
6 <= 
d
      >=  (b !=  7); end 3'bxx1: begin t[8:8] += 17 || 	b? a :  a ^~  a; t[8:8] =  g -  (& d +  b); end -2: begin t &= $signed({12'(k[1] -   s3[2:1]), PU}); t[7:2] =  (1'sh0 *  33'b11011000111001010100110101010011 ? {y} :  c <<  9) ? t[s3 +: 3] *  g :  $unsigned(2); end default: begin t =  15 >>  5; end endcase end end end -2: begin begin if (e[s3 +: 2]) begin begin if ((h ? c :  8) !=  (8'sh6 ||  b)) begin t =
       h ^  18 *  (y ^  g); end else begin t =
 e  &&  d; t =
 y[s3] <<  9'(y); end end end end end 4'd11, 0: begin begin if (& t[2:0] >=  /* x */ f) begin t[4] ^= k ? $signed({3{b}}) :  c >>  9 ? s3 :  ~& a; t ^= 2'sh2 +  (e[s3 +: 1] &  y) <=  (PU ===  {f[a +: 4], y, f[9:9]}); end else begin begin if (- b >=  a  >>  (c[3:2] >>  t[8:7])) begin t ^= f -  c; end else begin t[5] |= ~& 8'd172; t =
       {2{b}} *  g[c]; end end end end end -3: begin t >>= s3; t =  ! (x
      ==  d !=  (y ===  x)); end default: begin t >>= (b ? h :  x) %  8 +  (! x + d[d[2:0] +: 3]); end endcase begin begin t[c[1:0] +: 2] <<<= ('h3 ? e :  2'd1) &  // y + z
  t ^~   y[6:0]; begin if (signed'(e)) begin t ^= {5'(g <<<  5), e, 12'(y)} %  16; t =  ~& 1'sh0 ? a :  8'b1111000 <= 
      a; end end end begin if ('he3) begin t[1] =  $signed(t) <=  a; end else begin begin if ($signed(s3) <=  d <<  9) begin t <<= ~ // y + z
  (h[31] -  d); t += g  +  (x /* x */ ^~  t[8:8]); end else begin t =  t5'((g & 
'0) %  8); end end t[c[1:0] +: 1] =
 k *  ('h5 /* x */ /  5) ^~  (h ? 16'b11110010111100 : // y + z
   k ~^  PU); end end t[5:5] =  d; end t =  k >  (b ===  3'sh0 ? g <=  t :  h); if ($signed(t
      ? s3[1] :   a) ^  e[1] &  1) return 2'sh0&  h ||  t5'(s3) <=  c; return t; endfunction
  function automatic [7:0] f1(input signed [7:0] x, input signed [7:0] y); reg [15:0] t; t = y *  (d -  ~^ a); t |= (17 ? 32'd508183871 >  h[12:7] :   y%  2) /  5; begin if (& t) begin t <<= s3 ~^ s3 ^  s3; t[15:15] =  k? (d	||  e)^ x[s3] %  5'd9 :  '1	&&  b /* x */ > 
      t; end end f1 = d >=  d; endfunction
  always @(posedge clk) begin : b0 automatic logic [11:0] t0_0 = k ||  & f; automatic logic [6:0] t0_1 = c[3:3]; t0_0 |= t0_1; t0_0 <<<= g[11:3] >=  {12'(e), t0_1}; q0 <= - b ; end
  wire signed [19:0] w1 = (h[23:11] ? g :  h) ? & e[s3 +: 2] :  20'(f <=  k);
  assign q1 = f0(a, f + 
(f &&  f));
  t5 r2;
  always @(posedge clk) begin casez (e[1:0] + 1) default: begin begin if (| (h[4] == 
      a)) begin begin if (k
      +  (b <<  5 ? k[35:25] :  33'd7794551327)) begin r2[4:4] <=  s3 <  f[9:2] > 	b <<  3; r2 <=  {PU, w1[d[2:0] +: 4]} !=  c; end else begin r2 <=  9'(s3); r2 <=  {s3} /  8; end end end else begin r2[1] <=  c ~^  k ? (d	<  w1) *  f :  h[26:17]; end end end 0: begin begin begin if (e %  7) begin r2[4] <=  {9'(f // y + z
  ||  b ? e
      <<< 
6 :  $unsigned(s3)), 9'(f0(20, a)  %  5'd9), PS}; r2 <=  w1[16:13] - 	1'b1; end else begin r2[1:0] <=  ~	(w1 // y + z
  >  h >>  8); end end r2 <=  $unsigned(d); end end endcase q2 <= r2 ^ d; end
  int r3;
  always @(posedge clk) begin r3 <=  PN; q3 <= r3 ^ d; end
endmodule
