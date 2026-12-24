module gf1032(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [12:0] q1, output reg [12:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [10:0] x, input signed [2:0] y); reg signed [15:0] t; t = $signed(s3[1:1])  ^  k ? 11 :  $unsigned(a) ==  c; begin if (x[8:7] -  // y + z
  13) begin t >>>= k[26:21] &&  (g ||  t) && (y || 
e[c[2:0]] ? d :  f[d[2:0] +: 4]); end end begin begin if ((k && 
      ^  c[2:1]) &  (~& a ~^  x[4])) begin case (e[1:0] + 1) 2: begin t <<<= x >>>  9 ^  (PN ^~  x) -   y; t[14:13] = // y + z
   y ===  (e &&   t &&  {8'(x)}); end 2: begin t[15:15] =  $signed(b) <<  d ^  // y + z
  y[2:2] &  f >>>  3; end 3: begin t <<<= g[c] |  e[7:7] ? s3 :  h; end default: begin t =  & (h >>  4); t[13:13] =  g; end endcase end end t =  {c}; end t >>>= (b <  b)>>>  x
      ? g === e :  t ? {10'(h)} :   c[1] &  g; f0 = a	<=  $signed(a) <  ^ t; endfunction
  logic [15:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PU; else r0[15] <=  (k ===  (1'b1  ~^  d[5])) >>>  ((e ===  0) >>  6);
  always @(posedge clk) q0 <= r0;
  reg [6:0] w1; always_comb begin w1 = 3'd4; w1 =  a; begin if (~| (b? b :  20) %  8) begin w1[0] =  c; begin if (4'(k) -  20'({PS, 2'(s3), PU})) begin w1 <<= f; begin if (d[6:0]) begin w1[4:1] += e %  7; w1[6] -= a // y + z
  +  !	h >  f; end else begin w1[5] =  {2{PU}}; end end end else begin w1 =  c; w1[6:3] =  w1; end end end else begin case (e[1:0] + 1) default ; 2: begin w1[5:4] =  (c ==  d[6:4])%  4'sd5; begin if (h ? 8 :  e[c[2:0]]) begin w1[5:3] >>= r0[8]  <<<  s3; w1[5:1] -= {2{c[2:2]}}; end else begin w1 =
 | f[12:6]; w1 <<<= 14 %  1; end end end 4: begin begin if (e <  (b &&  /* x */ r0)) begin w1 =  g[11:11]; w1 ^= - '1  &  r0 |  ~|	(d[c[2:0]] >>>  0); end end end 2: begin begin if (~& (~| w1) ? $unsigned(33'sh845cb0c8) :  + 1'd0) begin w1 <<= & (e >>>  (r0 > 	a)); w1[4:2] =  (e +  f[10:10]) *  a; end else begin w1 =  $signed({10'(f), b, d}) >>  0; w1 >>= b	>= ~
r0 && w1 ===  w1; end end w1 =  s3 ^   ! c[3:2]; end endcase begin if ({b}) begin w1 ^= {a, c[1], e[6]}; w1 =  b ===  ~& b; end else begin begin if (g) begin w1[1:1] =  $unsigned(16) -  $unsigned(4'b1101); end end begin if ({w1, d}) begin w1 =  ! /* x */ ((k ? k :  g)
<<  r0[0] %  5); w1 = 4'('h2); end else begin w1 =  + a <<<  7 &&  (33'b11100001000000000010100101000111 ^~  s3[2:2]) >>>  5'sh0; w1 =  | w1; end end end end end end end
  always @(posedge clk) q1 <= w1;
  always @(posedge clk) begin : b2 automatic logic signed [6:0] t2_0 = ~ (~& $unsigned(w1)); begin if (+ r0) begin t2_0[2:2] =	 (g <<<  8) /  4; end else begin begin if (~ b) begin t2_0[2] =  k; end else begin t2_0 -= {c, s3[0:0]} << 1>>>  7; end end t2_0[1:1] =  k |  s3; end end begin if (| b) begin t2_0 =  r0 >>>  1 <<  9; end else begin t2_0[5] ^= ((e[d[2:0] +: 4]	? t2_0 :  a)
      &&  t5'(g)) |  // y + z
  w1 /  8; t2_0[5:5] =  (e +  32'd348971460 || 
s3[0:0]) |  b; end end begin if ({g} |  w1) begin t2_0 =  d; end end begin case (c[1:0]) 2: begin casex ({a, b}) 2'd1: begin t2_0 =  | a; t2_0 += w1[4:4]; end 2'b0x: begin t2_0[6:6] =
 20'(~ r0 >=  32'd4177966771); end endcase end -2: begin begin t2_0 =  k /* x */ >=   b >=  (s3 <<<  k[23]) *  (33'b11110011010110000011100101111101 ? a
      :  e[7:6]); t2_0 =  s3; end t2_0 >>>= a; end 7: begin t2_0 *= a ===  32'd2809750417 ? {PU, PU, 4'(a)} :  g; end default: begin t2_0 <<<= h[d[4:0]] <=  (~& s3 >=  (h[25:16] ==  f[10:10])); end endcase casex (d[7:5]) 4: begin t2_0 <<= r0 |  $unsigned(b) ? ! ('h343446cc -  d) :  {k, g}; begin if (r0
      <<<  7) begin t2_0[4] =  r0; t2_0 = (k ? h :  d[7:1])  /  7; end else begin t2_0 &= a ===  (e  >  a ~^  d); end end end -2: begin t2_0 =  {7'((t2_0 <<  d)	-  2'sh3), c[c[1:0]]}; end 2: begin casex (d[7:5]) 3'b111: begin t2_0 =  ~& f; end 3'b?10: begin t2_0 =  11 /  2; end endcase end -3: begin casex (e[1:0] + 1) 2: begin t2_0 =  t2_0; t2_0 =  $unsigned(a
      ? r0 :  b); end 1: begin t2_0 <<= ^
d[6:5] /  1 %  16; t2_0[0] =   g; end 4: begin t2_0 =
       c
==  9 ||  (t2_0 ? c[0]	:  2) *  f; end 0: begin t2_0 =  ~ f /* x */ |  {f, w1}; end default ; endcase end default: begin begin if (PI |  (w1 ? c[1] :  d[0:0])) begin t2_0 =  d[7:4]; end else begin t2_0[0:0] =  9'sh88; t2_0 &= (b /* x */ >>  9) -  (f0(b, c[c[1:0]]) -  h[19:16]); end end casez (d[7:5]) 3'b110: begin t2_0 >>= 14 /* x */ ? b :  k; t2_0 >>>= h <  (c ? c :  c ^  r0); end 3'd4: begin t2_0 =  $signed(c >=  {PS, a}); t2_0 >>>= ((g ? b  :  g) >= 	'hb8) / 	3'sd2; end default ; endcase end endcase end q2 <= h /* x */ +  2 ; end
  logic [3:0] w3; always @* begin w3 = + ((s3 ===  c) /  7); w3 >>= (h[d[4:0]] +  (c ===  k))  %  7; begin if (2 ==  c ? ~^ f&  a
:  w3[3:3]) begin w3 >>>= | (d !=  w3); casez ({a, b}) 2: begin w3 =
       (8'd153 ^~  w1) >>>  (2'sh0 >>  {f, PU}); begin if (r0) begin w3[1] ^= ~| a; end else begin w3 -= $unsigned((h ? h :  d) >>>  'h1); w3[2] =  {PU, d, 11'(d %  16)}; end end end 2'b01: begin w3 =  b >  // y + z
  |	(w3
~^  r0); w3 <<<= $unsigned({e, k[22:2]}); end 2'b1?: begin begin if (d[3] >>>  8) begin w3 = /* x */  | ((b >  b) >>  0); w3 = $signed(b -  (c <=  d)); end else begin w3 |= k; w3 =  ^ f; end end end 2'b??: begin w3 >>>= t5'(f <<  b); end default ; endcase end else begin w3 =  e[c +: 4] >=  k; w3 -= b >  h; end end end
  always @(posedge clk) q3 <= w3;
endmodule
