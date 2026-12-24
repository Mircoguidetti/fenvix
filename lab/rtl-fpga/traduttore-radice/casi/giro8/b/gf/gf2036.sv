module gf2036_c2 #(parameter N = 8, parameter signed [5:0] K = -8) (input clk, input [3:0] x, input [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y >>> 1;
endmodule
module gf2036(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg signed [0:0] q1, output [18:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [3:0] x, input [2:0] y); reg signed [8:0] t; t = b; t =  ~ a; begin if (16'd11195) begin casex (e[1:0] + 1) 0: begin casex (c) default ; 4'b???1: begin t = // y + z
   $signed(t[8:7] ~^  y); t =  t >  + g[14:10]; end endcase begin if (f &  x >>>  5) begin t =  e <=  a ||  s3; end end end default: begin t =  t[4]; t *= x[2] %  1; end endcase end else begin begin if ($signed(a) /  4) begin case ({a, b}) -3: begin t[4] =  {PS}; end -1: begin t[5:0] ^= g[15:15] ||   8'shf3; end default: begin t =  $signed({PS}); t[4:1] *= (e ^ 
      9'shad) *  !	b ? ~| (x ===  f) :
 (t <=  x[2:1]) >>  7; end endcase case (s3) 5: begin t =  y *  (d ~^  32'sheff534cc); end 4'd15, 1: begin t =  e	===  k ~^  5'b111 ? b :  a; end 3'd5: begin t <<<= y[1] == 	! (t <= 
      5'd18); end default ; endcase end else begin t[c[1:0] +: 2] >>>= h; end end end end t =  ~^ t; if (& h[31:30]) return $signed(t); return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [15:0] t0_0 = (33'sh100996247 ? a -  5'd25 // y + z
  :  |
      d) >>>  2; t0_0[14:13] |= g !=  $signed(h); casez ({a, b}) 5: begin begin if (f[12:11] ^~  32'd3346904585) begin t0_0 =  ~| ({9'(g[13:8]), 10'(3), c} ||  ~^ a); t0_0[c[1:0] +: 4] = // y + z
   & (~ k +  f); end end t0_0 =  4'(g); end 2'b1?: begin t0_0[15:12] =  ((g[10:10] ? c :  t0_0) |  a ===  b)
>  {PS, g}; end default: begin begin if ((t0_0 >= 
e ? t0_0[a +: 1]>  k[14] :  e - 	a) %  4) begin begin if (- 10) begin t0_0 >>>= $signed(e[0]); end end case (d[7:5]) 4'd4, 2: begin t0_0 =  {f[8:8]}; end -2: begin t0_0[8:7] += t0_0[15:13] ^~ 16'b110100010101100; t0_0 =	 (e ^~  k) ===  a; end 3'd6: begin t0_0 =  h[18:3] <<<  4; end default ; endcase end end end endcase t0_0[15:15] =  h[19:10] ? ~& (s3 >>>  9) :  f ? c :  t0_0[13]; t0_0[c[1:0] +: 1] =  {d}; q0 <= $signed((k ? f[s3 +: 4] :  c) >>>  4) ; end
  logic [32:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 99; else r1 <=  - c >>  a;
  always @(posedge clk) q1 <= r1;
  wire [15:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf2036_c2 u2 (clk, r1, (k >>  // y + z
  8) *  (g ^~  d) ? k <<< 	0 :  c, z2, v2);
  always @(posedge clk) begin : b3 automatic int unsigned t3_0 = g; begin t3_0[1:1] =  (s3 <  t3_0[a +: 4]) <<<  3; t3_0[14] =  + s3; end begin if ((PN >=  d <<  1) >>>  ((k ? f :  g) <<  1)) begin casez (c)  5: begin t3_0 >>>= c <  r1[c +: 4]; case (s3) 3'd0: begin t3_0[24:24] =  ({r1, t3_0[24:0], g} ~^  a) /  8; end 0: begin t3_0 =
       k[34]
      ? t3_0[30:27] !=  h[d[2:0] +: 1] ? f| 	a :  b :  unsigned'(4); end 3'd2: begin t3_0 =  g[9]; t3_0 =  f; end 4'd9, 0: begin t3_0 =  (t3_0 &&  9'sh5f >=  t3_0) << 	3; t3_0 =  t3_0 <<<  0; end endcase end 4'b1111: begin begin if (b ~^ 
      a) begin t3_0 -= g &&  {4'(e)} >  {c[0]}; end end end 4'b0?1?: begin t3_0[27:14] =  t3_0; t3_0[0] >>>= c ^  (e *  'h7 ||  f); end endcase case (c) -2: begin begin if (h ? d :  d[2] <=  -	k[s3 +: 3]) begin t3_0[5] =  (a | r1) // y + z
  >=  (t3_0 <=  (s3 ? b :
 s3[1:0])); end else begin t3_0 =
 18 ? e :  (c ? d[7] /* x */ :
       'h56) +  9'd155; end end end 4'd1: begin begin t3_0[26:3] =  f[12:9] !=  b; t3_0 =  (b <  e ? PU ===  f : /* x */  k) ? b >=  c[2:2] ? ~ t3_0	:  f :  c; end end 5'd7, 1: begin t3_0[d[1:0] +: 1] <<= a; end default: begin case (c) 5: begin t3_0[29:24] =  {3{h[30:29]}}; end 4'd3: begin t3_0 =  k ==  d
      |  5'b10101 >=  b ===  s3[2]; end default: begin t3_0 =
 | (b >=  16'b1001010100111100 <  (r1 // y + z
  ^~  c)); end endcase case (c) 5: begin t3_0[21:18] =  (s3 ^  b) %  8 ||  a; end 5'd18, 1: begin t3_0 =  h %  4 ||  e ? t3_0 :  h; t3_0 =  9'(g) /* x */ ^  {a, 6'(f0(e[4:1], e)), c[0:0]}; end -3: begin t3_0 =  $signed(b); end default ; endcase end endcase end else begin casez (c[1:0]) 2'b01: begin t3_0 =  s3 >=  g |  {1'(d), 2'({4{s3}})}; end 2'b01: begin t3_0 =  ((s3 /* x */ ? f[7:4] :  r1) |   g) <  b <<<  (g &&  h); case ({a, b}) -2: begin t3_0 &= s3 <=  t3_0[c +: 2] >>>  7; end 2'd3: begin t3_0[d[1:0] +: 2] =  a -  /* x */ (h >=  e[c[2:0]]); end endcase end 2'd0: begin t3_0[31:26] =  'h8e <=  'h0; t3_0 =  f ? r1 +  e <<<  f :  9'd356 >  signed'(a); end default: begin case (s3) -2: begin t3_0[d[1:0] +: 2] =  t3_0; end 6: begin t3_0 =  k[37:9] ==  a %  3'sd2; t3_0 =  s3; end 1: begin t3_0 *= {PS}; end 3'd5: begin t3_0[27] =  $unsigned(~& (PS ||  c)); end default: begin t3_0[26:15] =  (b <<<  b ===  r1[c +: 3]) <<<   4; end endcase end endcase t3_0 =  (e ? b :   r1) <= 
      {3{PU}}; end end begin if ((t5'(t3_0[g[4:0]]) <<< 2) + 
      (PU ? d:  e)) begin casez (c[1:0]) 2'b?0: begin begin if (! r1) begin t3_0 =  t3_0[d[4:0]] <<  k[17:10] -  t3_0 ~^  /* x */ & k[d[2:0] +: 3]; end else begin t3_0 =  {c, e[6:1], d}; end end begin t3_0[8] <<= g[8:8]; t3_0[27:9] =  c  ===  ($signed(r1[12:12]) &&  h *  d); end end 0: begin begin if (t3_0 /* x */ >> 
      a ? t3_0 :  & (d[6:4] &  s3)) begin t3_0[29:0] *= f[4:4]; t3_0 =  8; end end begin t3_0 =  s3 &&  // y + z
  b ||  k; end end 3'd4, 2: begin t3_0[13] =  $unsigned(e)  !=  $signed(t3_0+  32'sh9e72db94); case (s3) 4'd6, 1: begin t3_0[11] =  ^ (a -  (t3_0 >  g)); t3_0 =  a; end 4'd9, 1: begin t3_0 =  f &&  g; t3_0 = /* x */  & (d ===  e	&  h); end 4'd8, 0: begin t3_0[30:29] =  (k <<<  3 ||  b) &&  d +  r1[10:10]; t3_0[25:24] =  b
==  a ~^  3'd4; end 3'd4: begin t3_0[12:2] &= '1; t3_0[31:9] =  (d ||  (c ? c : // y + z
   33'd2354593300)) !=   (1'sh0
^  32'b10100101010111011000010110101010); end default: begin t3_0 =  t3_0
^  h *  b <<  k[s3 +: 4]; end endcase end 2'b??: begin t3_0[14:13] *= a ~^  e ? (k >  '1)>>>  3 :  h; end endcase end else begin t3_0[20] <<<= ($unsigned(r1)? k[10:4]>>> 5 :  b) ^  k &  f; end end begin if ($signed(2'sh0) != 
a ==  r1[26:6]) begin t3_0[25] >>= byte'(a) << (14 >  (s3 ===  /* x */ g)); t3_0 = /* x */  b; end end q3 <= h[g[4:0]] <<<  (b >>  8) ? (g -  a) %  5'd9
      :  byte'(t3_0) ? d :  b /  8 ; end
endmodule
