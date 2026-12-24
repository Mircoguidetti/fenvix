module gf1078(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [32:0] q1, output reg signed [12:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [3:0] x, input [7:0] y); reg [4:0] t; t = {1'(g /  /* x */ 5'd9), d, e}; begin if (g &&  (33'sh1c0d0c3c3 || 
      'hc5)) begin t[4:2] =  9'(d); end else begin t =  (x /* x */ ? h :  x) >>  8 <<< 	9; case (d[7:5]) 3'd7: begin begin t ^= ('h3e <  {h, PU, PU}) %   4'sd5; end case (c) 2: begin t -= c /  3'sd2 &  ~ {1{d}}; t =  f
<<  4 <=  (y >=  b !=  h); end default ; endcase end 4'd12, 1: begin case (e[1:0] + 1) 0: begin t =  s3; end 0: begin t |= $unsigned(t >=  c) +  b; t[0] = /* x */  (a ||  d[0]) <=  $unsigned(b); end 2: begin t[3] ^= {6'(g ? s3 :  c[3:1]), 12'(y)}	^  | g *  k[a +: 3]; t =  s3; end 4: begin t =   & (t
/  4'sd5); end endcase case (c) 4'd11: begin t =  g[c] ^~  e[1:1]; t =  h // y + z
  +  1; end default: begin t =  b -  a ? x :  k[d[2:0] +: 2]; end endcase end default: begin t =  h ===  (b -  /* x */ d	&&  /* x */ t); begin if (8'b1000111) begin t =  - s3[2:1]; end end end endcase end end t[4] =  (h <  t >>>  6) >>>  6; t =  ((a ^~  t) &  f) *  h; if (a <  t ~^  16'b1010100111101101) return d; return t; endfunction
  function automatic [9:0] f1(input signed [10:0] x, input [2:0] y); reg signed [15:0] t; t = 15; t[1] =  ~| (e ~^  x) <<<  4; if (~& h) return {a}; return t; endfunction
  reg [69:0] r0;
  always @(posedge clk) begin r0 <=  9 |  {g, s3}; q0 <= r0 ^ d; end
  always @(posedge clk) begin : b1 automatic logic signed [11:0] t1_0 = e; automatic logic [7:0] t1_1 = h - 
k[33:10]
      ===  d; automatic logic signed [69:0] t1_2 = (a &  s3 ? a : d[4:1]) <  b; casez (c[1:0]) 5: begin begin if (k <<<  0 <=  {s3} ? signed'(t1_1 ^ 	t1_1) :  f |  s3[2]) begin t1_0 -= (k[3:3] !=  h[7]) -  ^ (t1_2
      ? 2'd1 :  d); end end begin if (g) begin begin if (32'd3668158464) begin t1_0[c[1:0] +: 3] =  'h4; t1_0[d[1:0] +: 1] =  s3; end else begin t1_0 =  ! ({2{t1_1}} %  // y + z
  4); t1_2 = /* x */  ((h==  r0[66:43]) <<<  2) /  2; end end end else begin t1_1 =  $unsigned(s3) +  t1_0 >>  8; end end end default: begin t1_0 += (t1_2 ? t1_2 ^   'h7 :  g) -  (e[7:5] ? t1_0[9:7] :	 d[s3 +: 3]); begin t1_1[4:4] <<<= (d !=  e // y + z
  ===  t1_1) -  - c; t1_0[5:5] =	 e[7]; t1_2 <<<= t5'(h); end end endcase casez (e[1:0] + 1) default: begin t1_1 =  (d <  a !=  t1_2) +  a; end 4: begin begin if (c %  4 ~^  ~& b) begin case (d[7:5]) 3'd1: begin t1_0 <<= {s3}; t1_1 =   r0[42:24]
>>>  5 ? a :  g // y + z
  &&  h; end default ; endcase t1_1 =  $unsigned((a <=  b) >> 
4); end else begin t1_1 =  4'(t1_1); end end end endcase t1_1 =  t1_2[s3 +: 1]; q1 <= b <<<  6 ; end
  always @(posedge clk) begin : b2 automatic int unsigned t2_0 = (e |  (2'sh0	&&  b)) >=  (r0[65:38] *  g
? e^  e :  b); t2_0[4] =  -
f; begin if ($unsigned(e >  f[9:9])) begin begin if (t2_0 <<<  7 /* x */ ==  (k ||  t2_0 ^~  k)) begin t2_0[1] = /* x */  ^ (k /  4'sd5); t2_0[11:9] -= f >> 0; end else begin t2_0 ^= (k ===  a) <  r0 &  f; end end t2_0 =  f[c +: 1] >>>  7; end end t2_0[20] =  (d +  d[7:0]) *  h; q2 <= f ; end
  always @(posedge clk) begin : b3 automatic byte t3_0 = + 9'(h ^  g); automatic int unsigned t3_1 = r0; t3_1 =  (a ==  (1 ? b :  t3_0)) <<  9; begin if (d[5:1] *  (b |  h)) begin begin if (e[5] >=  '0  ^~  20'(s3 %  4)) begin begin if (~^ (t3_1 ===  t3_0 >>   2)) begin t3_1 =  $signed({3{PU}}); end end begin t3_0 *= $signed({8'(11), e}); t3_0[7] += h[7] ^~  r0 |  + e; t3_0[5:5] =  e ? (5 ? a :  r0[36:35]) ? a :  h !=  r0 :  h; end end end end else begin begin if (e < 
      ~^ (a
      !=  t3_0[7:5])) begin begin if (r0[45:42]) begin t3_0 <<= 4'd7
>>  (r0 <  byte'(d)); t3_0 =   {c}; end else begin t3_1 =  h; end end end end t3_0 =
       ^ (a <<<  1); end end t3_1[29:29] =  !
c&&  /* x */ c; q3 <= (b ~^  t3_0) +  /* x */ {PS, k} ^  int'(t3_0) ; end
endmodule
