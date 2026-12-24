module gf38(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg signed [63:0] q1, output reg [3:0] q2, output reg [7:0] q3, output reg signed [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input [2:0] y); reg signed [15:0] t; t = {k, f} -  c <  (4'b1101 ? {h, x, b} :  ~ a); t = // y + z
   {3{2'(byte'(d %  a))}}; casex (s3) 3'b1xx: begin begin if ('h1b0bf73e +  ({x} <<  6 >>> 	g)) begin t[15:15] =  | x[2]; begin if (f[s3 +: 2]) begin t[14:3] =  20; t =  k; end end end else begin t[d[1:0] +: 4] *= c <  (a ^~  (c
      !=  x ? x :  h)); end end end -3: begin t[d[1:0] +: 4] >>= b // y + z
  ? 2 ~^  d ^  {7'(s3 >  g), 6'(g[c] <<  g[c]), 3'(x[3] ? c[3:0] /* x */ :  b)} :  k *  (t[10:9] /  8) <=  e[3]; t =  (14 ==  1'd1) >  ((s3< 
g[8:3] |  /* x */ 9'(x)) >=  $unsigned(e ===  t)); end endcase t =
       ((e[7] !=  h) <  {e, g, 9'(t ~^  2'd0)}) -  f; if (a %  2 <<<  f) return ~^ ((b inside {4, [1:85]})	/  7); return t; endfunction
  logic [69:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else r0 <=  g[d[3:0]] >> + PU;
  always @(posedge clk) q0 <= r0;
  reg [31:0] m1 [0:7]; always @(posedge clk) begin if (b -  h[19] !=  ~&	(~& (d[d[2:0] +: 3] ? b	:	 b))) m1[d[2:0]] <= d ^~  {h} *  s3[2:1]; q1 <= m1[s3] ; end
  t5 r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PS; else begin if (f) begin begin if ({PS, e, PS}	>=  ~& $signed(c)) begin r2 <=  k[37:33]; r2 <=   9  <<  (e inside {8, [0:32]}); end end end end
  always @(posedge clk) q2 <= r2;
  logic [7:0] r3;
  always @(posedge clk) begin r3 <=  ~ (h >>  0 <<<  4); q3 <= r3 ^ d; end
  always @(posedge clk) begin : b4 automatic logic [2:0] t4_0 = $unsigned(r0 ? 19 :  k *  'ha0) >  e[s3 +: 3]; t4_0[1] -= & a; begin case ({a, b}) 2'd1: begin t4_0 =  | (d ||  f); end 3: begin t4_0[2] =  4'(e &  k[27:11]) ==  (15 <<<  $signed(3)) %  g; end default: begin begin t4_0[0] =  {r0[d[2:0] +: 2], 12'((a ~^  h) <<  1)}; t4_0 =  f0(c, g >>  7) ^~  h[d[4:0]]; end end endcase casex (d[7:5]) 3'b?x?: begin begin t4_0 =  $signed($unsigned(& r3)); t4_0 =  (g? k :  r3[7:6])
>  r0 >=  32'sh8798dd3c >>  8 // y + z
  ? r3[s3] :	 ^ 2; t4_0[1:0] =  (byte'(r2) < 	f[a +: 2] >>  2 ? 7 :  t4_0	<<  4) !=  e; end t4_0 =  e; end default: begin t4_0 = f0({k}, $signed(a ? g[c] >> 6 :  g[10])); end endcase begin if ((r2 >>>  r0 ? k[34] ? h :  e :  c[3:3]) /  a ? r0 :  r2[4:0] ^~  {e, PS} -  3'd2) begin t4_0 >>>= b; t4_0 |= & (^ r3	? & g :  r0); end else begin t4_0 =  {b, g, PU}; t4_0 =
 (g ? f[11:8]
:	 4) %  8  ||  d; end end end begin begin if (t4_0[2:2] inside {3, [2:71]}) begin begin if (e // y + z
  <<  'h61c78506) begin t4_0[1:0] =  $signed(r2 /* x */ *  f[a +: 3]); t4_0 =  {PU, b}; end else begin t4_0 =	 & f[7:6]	? f[c +: 1]	&&  s3 ^~  1'd0 ^  h	:  r3; end end end else begin t4_0[2:2] =   ~& (b inside {9, [5:22]}); case (c) -1: begin t4_0 =  t4_0; t4_0 >>>= - e; end 1: begin t4_0[2] =  {r3[4:2], t4_0} ~^  c /  5; t4_0 =  f0(r0[65] /  3 ^~  f[c +: 4] >  h, c[3:0]) ~^  d[4]; end -3: begin t4_0[1] =  (^ r3 |  {f, 3'(r2)}) <  $signed(r3 & 	(k ? 16'shca91 :  f[10:8])); t4_0 =  ~^e; end default: begin t4_0[0:0] =
       d; end endcase end end end t4_0[1:1] =  '1; q4 <= (c[2:2] !=  16'd61933 -  r2 ^~  /* x */ (c[c[1:0]] ^  c))
      >  (d <  f >  {PS} -  d) ; end
endmodule
