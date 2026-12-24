module gf1051(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [12:0] q1, output reg signed [3:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [10:0] x, input [2:0] y); reg [15:0] t; t = t; casez ({a, b}) 2'b01: begin begin t ^= h ? !	32'b1011010110110010100000111000110  :  | '1 |  x; t =  33'b11001010010111001001011011011101 ? ! 11 :  c; begin if (+ b) begin t[9:0] += (x !=  a <<<  b) <  ((e ^  'h2825f9a0) >  + k[38:7]); end else begin t =  g; t[d[1:0] +: 2] =  s3 >>  ~|	b ? {PU, e, y} /  16 :  e ? $unsigned(h) :  d % 3'sd2; end end end begin if (- y !=  c *  6 ^~  d >>>   1) begin casex (d[7:5]) 4'd6, 2: begin t =  e; end 3'b010: begin t <<= - e; t ^= (d ||  h-  e) +  ({f[c +: 3], 6'('h4), y}	===  t5'(s3[0])); end -3: begin t =  {c, g, PU}; end 3'b0?1: begin t[12:6] =  h; end default: begin t[9:9] =  {c, h} ^~  e; end endcase t[7:0] |= h +  'h1 +  x ? - (s3 ~^ 
k)	:  a ^   h; end else begin t =  $unsigned(f >=  f) <<<  5; begin if ((t[c] ~^  /* x */ b) >  'h64) begin t[15:15] -= (a <  t ? h ? x :	 h  :  k[a +: 1]) ~^  e[7:5]; end else begin t =  a	^~  e[s3 +: 1]; t[12] *= - f; end end end end end default ; endcase t[9] ^= - 2'd0 - 
((a ? y :  4'b101) &  3'b101); if (d[d[7:5]]) return x[9:1]
      >=  ('h51adfe7 >>  b) +  h; return t; endfunction
  reg [32:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else r0[28:20] <=  s3 >=  c;
  always @(posedge clk) q0 <= r0;
  logic signed [7:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else begin if (3'sh4 >  s3 &  a ||  b) begin r1 <=  h /  7; begin if (d <=  (d ||  k) !=  ~ // y + z
  b) begin case (c[1:0]) -1: begin r1[7:7] <=  ~| (a ? k :  d) ? d :  7 <<<  2; r1 <=  (s3 !=  b) <<  h ===  (b !=  a) /  3'sd2; end endcase case (c[1:0]) 3: begin r1 <=  (a==  b) *  0 <=  ! /* x */ h; r1[4] <=  e -  (k <= 	s3); end 2'd0: begin r1 <=  (~& k |  (PS  ||  d[5])) ===  (c[2:2] ? b ? a :  b :  s3  ? h : /* x */  f); end 5: begin r1[d[1:0] +: 1] <=  a <= (~|
      c >=  s3); r1[4:3] <=  (b *  1'b1 >=  k) /  3; end endcase end end end else begin begin if ((h <<<  b ? f[7:1] *  d :  f[6:4] +  b)
|| 
      32'd2724875433) begin begin if (r0) begin r1[6:1] <=	 16 <  a
      / 
      16; r1[c[1:0] +: 3] <=  g; end end begin r1 <=  h[g[4:0]]&  b < $unsigned(g[7:1]); r1 <=  ~ c; end end else begin r1 <=  ^ ((c /* x */ >>>  7) /  3'sd2); end end end end
  always @(posedge clk) q1 <= r1;
  reg [3:0] m2 [0:7]; always @(posedge clk) begin m2[c[2:0]] <= t5'(k ^~  a !=  4); q2 <= m2[c[2:0]] + e; end
  logic [30:0] r3;
  always @(posedge clk) begin r3 <=  e[6] -  f0(3'sh6, h) >=  PS; q3 <= r3 ; end
endmodule
