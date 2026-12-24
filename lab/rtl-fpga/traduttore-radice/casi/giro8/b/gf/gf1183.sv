module gf1183(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [12:0] q0, output reg signed [0:0] q1, output reg [3:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input signed [2:0] y); reg signed [8:0] t; t = x >  ^ (h[s3 +: 1] ==  e[7:7]); begin if (d ? x  :  b) begin casex (d[7:5]) 4'd7, 1: begin t <<<= b
>=  d[5:1] ? 6 :
       {PS, t}; begin t[8] =  {7'(x &  3'sh5), PS} <  h; end end default: begin t *= e[3]  &  d[c +: 2]; t[7:3] =
       (b <<  6 ||  /* x */ PS) != f <  g; end endcase begin if (signed'((c ^~  t) *  d)) begin begin t =  3'b1; t <<<= ~| y %  16; end end end end end if (f[d[2:0] +: 3] ==  3'b11 ^~  (h[d[2:0] +: 1] ^  a) <<  2) return ! (17 ==  s3[2:1] < a); return t; endfunction
  wire signed [7:0] w0 = k[s3 +: 4] /* x */ *  b;
  assign q0 = s3[2:1];
  always @(posedge clk) begin : b1 automatic shortint t1_0 = byte'(d); automatic logic signed [2:0] t1_1 = ~(!  k); t1_1 =  b; case (d[7:5]) -2: begin casez ({a, b}) 2'b1?: begin begin if (12) begin t1_1[2:1] =  ((c ? d :  h) ? b :  f[12:4]
      >  t1_0[5]) *  (17 ? h[g[4:0]] :  h); t1_0 =  f0(a /  5, f); end else begin t1_0[15:9] =  (h && k) *  (^  f ? e[6:2] :  t1_0[3:3]); t1_1 =  ~| t1_0[13:4]; end end t1_0 =  d[5:4]; end 2'b?0: begin t1_1 =  (PS ==  s3 &&  t1_0) !=  (g &  5'd13); end 4: begin t1_1 =  (b ^~  b) +  c; t1_0 =  s3[2:2] <  16'b111011101111 ? c -  /* x */ b !=  PU :  (s3 ? g :  w0)^~  | c[2:1]; end 2'b?0: begin t1_0 =  $signed(5'shd); end default ; endcase end -3: begin begin if ($unsigned(byte'(b))) begin t1_0 =  $signed(+ a); case (c[1:0]) 3: begin t1_0 =  ('h0 <  s3) *  (15 |  b) ? s3[0:0] : // y + z
   e; t1_1 <<<= {k[36:36], s3[2:2], f} *  ~& (d ~^  t1_0); end -3: begin t1_1 =  s3 // y + z
  ===  ((t1_1[2:2]	? g :  g) ? 9 /* x */ :  {12'(a), PS}); t1_1[2:2] += h; end 3'd4, 1: begin t1_1[2] =  4 >>  w0 // y + z
  <<  0 !=  b
*  t1_1[2:1] /  5; end endcase end end begin if (w0[d[2:0] +: 4] %  16 && 	4 <= d) begin begin if (d[4]) begin t1_1 =  h[31:24] ^~  a ==  s3 ^~  /* x */ g[15:14]; end else begin t1_1[0:0] =  a <=  (! t1_0 >  h); end end end else begin begin if (d) begin t1_1 |= (w0 // y + z
  >  w0) * 
      b // y + z
  ^~  (h ^~   e); end else begin t1_0[c[1:0] +: 3] |= e; end end begin t1_1 ^= $signed(e); t1_0[d[1:0] +: 3] >>>= 3'sh1; t1_0[5:5] = /* x */  t1_1; end end end end -3: begin begin if (((w0 | t1_0) &  {PU})  >>  $unsigned(w0[s3 +: 3])) begin begin t1_1 =  ($unsigned(d) |  (a ? e :  f)) >  (w0 <  (f[a +: 3] ===  t1_0[15:12])); end begin if (b) begin t1_0 += k ^  (h |  2'b11) <  c[3:3] <<  d; t1_0 <<= f0(f0(h[24:15], s3), t1_0[d[2:0] +: 3]) + 
      k *  (w0[c +: 4] |  t1_0); end end end else begin t1_0[12:2] =  w0[a +: 2]; end end end -3: begin case (d[7:5]) 4'd8, 2: begin begin t1_1 *= 3; end t1_0[4] =  (g >=  & c)
*  h; end 4'd14, 2: begin begin if (((c &&  e) &  (a &  w0)) +  20'(s3[2:2])) begin t1_0[1] =  {PS, t1_1} >>  6 ~^  (17 ? t1_0 :  w0 ===  b); end else begin t1_0 =  $signed({c[3:2], a, t1_0}); t1_0[14:5] =  ~^ (g >>>  9) >>>  1; end end begin if (d) begin t1_1 =  'h7cb1758b &&  & ('hfe <<  9); end else begin t1_0[c[1:0] +: 1] |= t1_1 <  k[34:24]; t1_0[9] =  8'sh43 // y + z
  +  a; end end end default: begin begin if (3'd3
*   h[c +: 4] <  {9'(b <<< 'h1)}) begin t1_0 =  e[5:2]; end end end endcase end default ; endcase case (c) default: begin begin if (g) begin t1_1 =  s3; end end t1_1[2] <<= ^ s3; end 1: begin begin if (1'sh1 <  w0[d[7:5]]
^   & b ? ~&
c // y + z
  :  (d >>>  // y + z
  2) -  k[32:31]) begin case (d[7:5])  -2: begin t1_1[0:0] =  ~& a ~^  t1_0 >>>  8 ^~  h !=  {4{a}}; end 4'd1, 3: begin t1_0 += b // y + z
  >=  g[c] /  5'd9 |  (f ? t1_1 :  t1_0 ^~  f); t1_0 |= ~^ 32'sh95be99f9; end 2: begin t1_1 =  (h ? - d[s3] :  g) ? f[s3 +: 2] -  (t1_1 <  e[7:3]) :  9'(t1_0)!=  (k ==  k[20]); t1_0[7] =  f0(d, c[c[1:0]] || 	f[7] <  d[2]); end endcase t1_1 = '1 << 	(a >>>  2) !=  t1_1; end else begin t1_1 =  {w0}; end end end endcase q1 <= f ? {3{c}} :  a ; end
  logic [2:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else r2 <=  {PU, PU} * h;
  always @(posedge clk) q2 <= r2;
  always @(negedge clk) q3 <= $unsigned((b <  /* x */ e) <<  9);
endmodule
