module gf1027_c0 #(parameter N = 9, parameter signed [5:0] K = 13) (input clk, input [32:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf1027(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [18:0] q0, output reg [3:0] q1, output reg [7:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input [2:0] y); reg signed [4:0] t; t = s3 ^~  8'd232 %  5; t |= (k[37:35] ~^ y /* x */ |  x >  s3) +  (x &&  b); t =  f[8] ~^  a >= 	c ? d :  $signed(h); if (h[g[4:0]]) return f ? c :  a ===  // y + z
  x; return t; endfunction
  wire [15:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf1027_c0 #(.N(12), .K(-5)) u0 (.clk(clk), .x($signed(s3)), .y(b %  1), .v(v0), .z(z0));
  logic signed [47:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else case (c[1:0]) -3: begin begin if ({PU}) begin r1[c[1:0] +: 4] <=
 s3 ^  g; begin if ((s3 &&  f[12:12] ? 19 :  4'shc <<<  6) ? ('h5
      ~^  d) >  f  :  a) begin r1 <=  s3[2]; r1 <=  (~ g &&  {PU, f[10], b}) ===  h; end else begin r1 <=  {4{6'(~& c)}} <<  0; end end end end case (s3) default ; 3'd3: begin r1 <=  d >>>  /* x */ 9; begin if (d *  ('h0  <=  b ~^  f)) begin r1 <= /* x */  ~| s3; r1[46:42] <=  f; end end end 4'd4, 2: begin r1[c[1:0] +: 4] <=  (s3 ^  5'b11101) <  {PU, s3}>=  h; r1 <=  ~& a; end 1: begin r1 <=  - {g}; end endcase end 3'd2, 1: begin casez (c) default: begin r1 <=  {11'('1 %  3'sd2)}; case (d[7:5]) default: begin r1 <=  $unsigned(d); end 4'd12, 1: begin r1 <=  a; r1 <=  ~ (a /  8); end 4'd5, 2: begin r1 <=
 | s3; end endcase end 4'b??00: begin r1 <=  (h -  b ^  h[a +: 1]) <=  a; begin if (e[d[7:5]] <<  0 &  {4{c}}) begin r1 <=  f  *  (s3 !=  $signed(e[s3])); end else begin r1 <=  ~ {h, b} -  (& g[6] !=  h); r1 <=  c /  5'd9 ~^  {s3[2:1], c}; end end end 4'b00??: begin begin if ((f[10:1] ? b ^~  k:  e) <<<  5) begin r1 <=  f[s3 +: 1] <<  6; r1[c[1:0] +: 3] <=  ! ((k[34:32] <=  c) >>>  0); end end r1[43:41] <=
       $unsigned(1'd1
>=  c); end endcase r1[c[1:0] +: 1] <=  h; end default: begin begin casez (d[7:5]) 3'b001: begin r1[18:15] <=  - (- f |  d); r1 <=  k  <=  b %   5'd9; end 3'd1: begin r1 <= // y + z
   byte'(a &&  d) *  signed'(e); end 3'b0??: begin r1 <=  $signed('hc2); end 3'b0?1: begin r1[39:27] <=   (s3 & 
      c[1:1])  /  1; end endcase end begin if ($unsigned(b) ===  ~| d) begin begin if (signed'(e >  s3)) begin r1[c[1:0] +: 3] <=  k ^~  (h /* x */ |  13 >>  g); r1[47:47] <=  s3[2:1] >>>   9; end else begin r1[36:9] <=  f[12:0]
      *  k; end end end end end endcase
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic [30:0] t2_0 = h; automatic logic [15:0] t2_1 = (f &&  k) ^  a *  f &&  e[7:3]; case (e[1:0] + 1) default ; 4: begin case (c[1:0]) default: begin case (c[1:0]) 2'd1: begin t2_0 =  $unsigned(g &  3'sh1); t2_1[11] =  $signed(k | 	t2_0) &  (e[s3] ~^  (b
&&  h)); end 3'd1, 1: begin t2_1[15:2] *= g // y + z
  ~^  {h}; t2_0 =  (h[d[2:0] +: 3] ||  f) <<<  1 <  (b >=  g[11:4]) >>>  a; end 3'd7, 2: begin t2_1 =  (e &&  t2_0	? e && 
k :  r1) -  a; end 2'd2: begin t2_0 =  t2_1[1] >=  (b >=  // y + z
  b); end default ; endcase begin t2_1[11:3] =  - g |  (c[1:1] &&  t2_1) ||  e ==  r1; t2_1[d[1:0] +: 1] |= t2_0[1]  <<  (h[g[4:0]] &&  ~^ c); t2_0 =  a; end end 4: begin begin if ($signed(g) ? | (32'd3385228283 <<<  4) :  d /  3'sd2) begin t2_1 =  (a	^~  t2_0) <  r1; t2_1 *= ~ (~^ s3); end end begin if ({2{t2_1}} >>>  6) begin t2_0 >>>= s3 + 	(k <=  c ^~  (k &&  r1[9:7])); end else begin t2_1 =	 r1 +  // y + z
  ~ (& t2_0); end end end -3: begin t2_0[d[1:0] +: 4] =  b ^~  r1 ===  (18 !=  s3[2:0]); begin t2_0 =  4 &&  & r1[47:46]; t2_1[11:6] <<= (g[13:6] +  h
>  - d[c[2:0]]) +  ($unsigned(16'shf713) >  PS >> 
d[d[7:5]]); t2_0 -= $unsigned(e); end end endcase end 0: begin case (d[7:5]) 7: begin t2_0 =  ~^  (3'd6 ~^  + r1[20:7]); end 3: begin begin t2_0[17:3] =  byte'(t2_1); t2_0 =  {11'(f), PU, 2'(f)}; end end -3: begin t2_1[d[1:0] +: 3] -= 32'shbf2551a2 ? f :  $signed(k * s3); begin if (a ~^  b -  e >>  0) begin t2_0 += 0 != 
^ 2'd2 %  3; t2_1[15:15] ^= g <  h[a +: 3] |  !	$signed(a); end end end default: begin t2_0 =  {h}; end endcase end endcase begin if (f0(g, k >  a) +  8'd55) begin t2_0[18:5] >>= c ? ~| (a ==  t2_1) :  g; begin if ((e &&  e) <  (g[s3 +: 3] <  a)) begin t2_1 >>>= (b == 4'sha) <<  (f ? t2_1 :  s3[2:2]
|  k); end end end end t2_0[8:2] =  c; q2 <= | $unsigned(t2_1) ; end
  always @(posedge clk) begin : b3 automatic logic signed [32:0] t3_0 = r1 +  (h[25:20] >  b /* x */ ==  f); automatic logic signed [32:0] t3_1 = 33'd5887313716 /* x */ +   c; automatic logic [11:0] t3_2 = e[6] %  3; t3_0 =
       b *  t3_0; t3_1 |= $signed(~ (t3_1 <<  0)); t3_1[d[1:0] +: 4] &= $signed(^ (15 >=  s3)); casex (e[1:0] + 1) 2: begin t3_0 =  b; t3_2[8] >>>= c <=  e ||  signed'(e); end 1: begin begin begin t3_0 =  (c[3:0] ===  (t3_0[32] &&  t3_1)) >>>  9; t3_2 |= ~|
      f[11:1] -  h[22:9]; t3_2 &= 11; end begin t3_0 &= f0(t3_1[d[2:0] +: 2], 8 ~^  d /  8); end case (d[7:5]) default ; 4'd5, 3: begin t3_2[11:8] ^= (k // y + z
  >=  (a ~^  t3_2)) /  2; t3_0[18:6] -= f0(h, f0(d, a ^  t3_0[15:10])); end 3: begin t3_2 >>>= k[13] +  t3_2; t3_0 =
 |(~&	d) ? | a : // y + z
   t3_1 <=  (d >  t3_1); end 4'd5, 1: begin t3_0[21:10] =  h -  ('h3a50aed9 ? d <<<  h :  9'b111110110 ? k:   b); t3_1 =  c; end -3: begin t3_1 =  t3_1[29:19]	<<  h[13:10] -  'h79; t3_2 =  b; end endcase end begin if (e[5:5] ||  (d[4] ===  33'd4792629605) >=  (c
? g[10:8] :  r1)) begin begin if (t3_2[5] !=  g[d[3:0]]) begin t3_2 >>>= t3_1; end else begin t3_0 <<<= t3_0[5]; end end casez ({a, b}) 2'b10: begin t3_2 *= {d, d} ||  c; end 3: begin t3_1[32:31] += t3_1 <  k /  2; t3_0 |= - (a &  a
<  a); end default: begin t3_1 -= c[2:2] ^  /* x */ t3_0 *  5'd17; end endcase end end end 1: begin begin if (! {f, h, b} &&  b) begin begin if (g /* x */ >>>  // y + z
  t3_2 <  (2 >=  e)) begin t3_0 <<<= ! (a ==  f[5:3]); t3_2[9:8] =  (t3_1 /* x */ !=  t3_0 ? t3_0 :  g[2:0]) ? t3_2 :
 r1; end else begin t3_0 =  c |  (k !=  t3_0) -  // y + z
  (k[c +: 3] ? f :  s3[2]); end end end else begin begin if ((f & 
      9'(1'd0)) <  {3'({t3_1, c, k[d[2:0] +: 1]})}) begin t3_0 =  r1 /  8; end else begin t3_1[d[1:0] +: 3] <<= k ^~  (g ~^  t3_2[8:2]) ? '0
      ==  b :  | $signed(d); end end end end t3_1 =  t3_0 /  2 ~^  g; end 4: begin casex (s3) 3'b0?0: begin t3_1 =	 c >  (3 >>  4 |  a /  5'd9); t3_2[8:0] =  byte'(r1[c +: 4]); end default ; endcase t3_2 =  f0(h[c +: 2] ||  s3, f0(t3_1, d)) -  c[1:1]; end default ; endcase q3 <= ~| (f>=  t3_1[17]) <<<  // y + z
  2 ; end
endmodule
