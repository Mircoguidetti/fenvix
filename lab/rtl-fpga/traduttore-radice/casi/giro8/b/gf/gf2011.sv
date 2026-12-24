module gf2011(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg signed [32:0] q1, output reg [12:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [3:0] x, input signed [7:0] y); reg signed [8:0] t; t = $signed(s3); begin if ($signed(f) ~^  ~& f[12] <  e) begin t[7:7] =  b; begin if ((- k[a +: 4] ? f &  d[5:1] : /* x */  b) &  e /  8 -  e[5]) begin case (c[1:0]) 2'd1: begin t[8:8] =  {2{h}}; t =  g; end 2'd2: begin t =  h >  (a >>>  3	>=  9); t =   $unsigned(2) ==  ~^ (g[c] >  8'b11011); end -3: begin t[8:1] =  (s3 ^  s3[2:1])	&  (16'b10001000011 <<<  8) -  k[14:4]; end default: begin t |= (~| t ? 33'b111111000010110110100000010001 :  1'd1 * f[s3 +: 4])
%  4; t =  ~^ d >>  7; end endcase end else begin begin if (PI) begin t =  b <=  y <<  4; t =  e[7:4]; end else begin t =  (d ||  f[s3 +: 4]) ===  (b ^  h) |  (y ||  k[39:39])  ===  h; t[5:1] &= ~^ ({x, d, x[c[1:0]]} ^~  d); end end t =  16'b1001100101000001; end end end end begin t =  c <<  9; t <<<= b // y + z
  ^~  /* x */ a !=  g >=  t[0]; begin begin if (k ? $unsigned(9'b100010111 !=  d) :  'h545bdf53) begin t[3:2] =  (g ~^  e ? y[7] ? 'h58823512 :  16'd33160 :  ~ b) >>  f; end else begin t =  b &&  b; end end begin t =  g; end end end f0 = f[10] <=  (h[d[4:0]] /* x */ |  ~ k); endfunction
  always @(posedge clk) begin : b0 automatic logic signed [47:0] t0_0 = ~ $signed(a); begin if (h[22:21] &&  ((1'd0 ? a :  t0_0) ? h :  '1 /  1)) begin t0_0[d[1:0] +: 2] >>= e >>>  6; end else begin t0_0 <<= $signed(h ? {1{f[11:8]}} :  4'(g)); end end t0_0 =  t0_0; q0 <= 9'sh1a7 ; end
  always @(posedge clk) begin : b1 automatic logic signed [30:0] t1_0 = f0(g, b); t1_0[25] =   ~^ {PS} /* x */ &  k[d[2:0] +: 1]; t1_0 <<<= d ||  h ==  s3[0:0]  <<  0; q1 <= a >  3'b1 ; end
  always @(posedge clk) begin : b2 automatic logic signed [30:0] t2_0 = (e ? s3 >>>  g : /* x */  d[d[2:0] +: 3] > 
      f[10:1]) // y + z
  %  8; automatic logic [7:0] t2_1 = a |  g <=  c; t2_0 =  | ((d ? e :  t2_0[10:7]) ===  a
+  f); casez (d[7:5]) -2: begin t2_0 =  (b !=  b ~^  f[c +: 4] <<  4'sh9) -  (t2_1 ^  (f ? k[25:8] :  s3)); casex (c[1:0]) 2'b0x: begin t2_0 =	 20'(33'd6773486353); t2_0 =  {PS}; end 2'bx1: begin begin if (f0(a ^  d[2:2] ==  t2_0, f ? g[13:12] ? '0 :  a :  1'd0 // y + z
  -  '0)) begin t2_1[1] >>>= a >>>  1 ^~  c; t2_1[d[1:0] +: 3] =  t2_1[s3] |  (k||  e); end else begin t2_0 <<<= (h ==  a) -  (s3
      *  8 &&  t2_0); end end end 2'b01: begin t2_0[1] =  t2_1 *  // y + z
  (c !=  g[13:12]) >  (5'b10110 // y + z
  >=  4'b1110 <<<  9); end default: begin t2_1 |= $signed(d) -  ((k &  t2_0) >=  3'sh7); end endcase end 3'b?10: begin begin if (- (2 >  3'sh1)) begin casez ({a, b}) 2'b0?: begin t2_1[5:4] >>= (b !=  g[14:14]) >= 	6 >>  e[5]; end 2'b?0: begin t2_1 =  {1{PS}}; end 3'd5, 1: begin t2_1 <<<= $unsigned(g ? g :  k) >=  ((s3 ||  /* x */ 9'sh13d) ~^  d[d[7:5]]); t2_1[1] =  $signed(d +  f[7]) >  3 >>>  f>>>  4; end default: begin t2_0 =  s3 ? b ==  s3 :  h; t2_1[7:7] |= h <<  9 |  'h23b7c8d <<<  6; end endcase t2_1 ^= & {t2_0, b, b}; end end end default: begin case (c[1:0]) 3'd3, 1: begin begin t2_1 =  $signed({t2_0}); t2_0 =  {PU, k[35:0], 11'(c >  t2_0
      !=  $unsigned(g))}; t2_0 =  PU +  33'sh1eb89df17; end casez ({a, b}) 0: begin t2_1 =  (t2_1 ? {t2_1}
:  g) *  (f[s3 +: 3] /  4'sd5 >>>  5); end default: begin t2_0[4] =  ~^ $unsigned(t2_0); end endcase end 2'd1: begin begin if (g -  ~& f) begin t2_0 -= f >>>  7>=  {h} ===  $signed(a); t2_1 =
 (t2_0 ===  t2_0[d[2:0] +: 2] === 	c) >>> 
7; end end end default: begin t2_1[4] = 1'sh0 ||  f; end endcase begin if ($signed(5'd17 == 	e[c[2:0]]) >=  $unsigned($unsigned(t2_1))) begin begin if ('h2a) begin t2_1[7:7] =  9'($signed(f *  a)); end else begin t2_1 =  2'b10; t2_1 =  t2_1[4] &  b; end end end end end endcase casex (d[7:5]) 3'bx10: begin t2_0[27:19] =  t2_1
/  7; t2_1[7] =
 a; end endcase begin if (k) begin begin begin if ((b ^  g ? h :  b)  &  (f0(k, b) ||  f[12:11])) begin t2_0 =
       + ((k |  s3[1:0]) <<  8); t2_0 =  (b -  g[d[3:0]]	===  d *  9) %  5; end end case (s3) 3: begin t2_1 =  k; end 1: begin t2_0[26:6] =  t2_0 ^~  (g |  6); end default: begin t2_1 =  $unsigned(a >>  0); end endcase t2_0[30:28] *= s3; end t2_0 =  d[c[2:0]] +  t2_0; end else begin begin if ($signed($signed(32'sh9adf737e *  h))) begin case (e[1:0] + 1) 2: begin t2_0[28:24] >>= h[10:3]  <=  e |  f ? (b ^~  g) /* x */ >  (c |  /* x */ k) :  g	? f[s3 +: 2] |  1'sh0 :  t5'(g); t2_0 = // y + z
   {PU, 11'((b &  s3) /  3), 2'(e)}; end endcase end else begin case ({a, b}) 3'd0, 0: begin t2_1 =  ~| 19; t2_0[17:0] =  ((c ==  s3) >  (2'sh1 >= 
      32'sh22201f58)) // y + z
  >>  8; end default: begin t2_0[d[1:0] +: 4] =  (4'd10	^  (2'd3 ? k :  19)) >>  6; end endcase t2_1 =  f %  3'sd2 ? d <  f // y + z
  ^~  e[6] :  d; end end t2_0 =  h / 
7 &  (g ^ 	18); end end q2 <= | (h[27:24] ===  b) ; end
  logic [32:0] w3; always @* begin w3 = (g <<  2) /  2; casex (s3) 3'b01x: begin w3 =  f0(f[12:12], ~ h[27:24]); case (s3)  -2: begin w3 &= 16'd61549-  f0(w3[31:15], w3[3]) ||  /* x */ g[10:10]; begin if ((w3 // y + z
  >  c) >>  w3) begin w3 =
       $unsigned(b) %  5'd9; end else begin w3 >>= b; end end end 4'd15, 0: begin w3[25:23] >>= f0(w3 // y + z
  >>  c, f0(k, g[c])); w3 <<<= g - 	(b ~^  g) <<  14; end -3: begin w3 >>>= (d[5:5] &  d  ? b :  a) %  5; end endcase end 3'b1x?: begin begin casex (c) -2: begin w3 = {2{c}} ? d <<<  // y + z
  9 :  e; w3 = // y + z
   g |  !  a; end default: begin w3 =  + 1'd0; end endcase end begin if ($signed(h[22] /  5'd9)) begin w3 <<<= $unsigned(s3 >  a) |  {PS} <<<  2; w3 >>= b <  ((b &  '0) ===  b); end else begin case (e[1:0] + 1) 4: begin w3 |= f[11] <<<  2 ? 3'sh6 > 
{h, w3}
:  f[7]; end 1: begin w3[27:23] *= w3[15]; w3 =  a; end 2: begin w3[6] =
       + (& 32'shd7f7acc7); w3[10:10] -= c[c[1:0]]; end default: begin w3 = // y + z
   - h[11:4] %  3'sd2 +  (a ===  d !=  4'(k)); end endcase end end end default: begin begin if ((c /* x */ ? w3 !=  7 :  e[7]) <  ((b ? 4'd1 :  c[3:0])? g[a +: 3] :  h[28:12])) begin w3 &= d; end else begin w3 =  (w3 ==  w3) <  // y + z
  d[7:7] & 
(h ? 32'b10010100111101110001001100 &  e :
 h); end end casex (c[1:0]) 2'b??: begin w3 =
       (s3[2:2] &&  // y + z
  g /* x */ -  /* x */ h) >  ! (0 /* x */ !=  f); end 2'bxx: begin w3 *= b; end 0: begin casez ({a, b}) 2'b01: begin w3 =  f0(h &&  k, - e); end 2'd0: begin w3[14] =  PI ? g[15:9] :  h; end -3: begin w3[c[1:0] +: 4] =  c; w3 >>>= PU ^  a; end default: begin w3[5] =  $signed(| h); end endcase w3[24:7] =  | b ==  f0(e[5], h <<  // y + z
  d); end 4: begin w3 =  ^ a; w3 &= e; end default: begin begin w3 =  16 <=  (k[31:20]  ? b :  1'd1 ^  h[1]); end end endcase end endcase end
  always @(posedge clk) q3 <= w3;
endmodule
