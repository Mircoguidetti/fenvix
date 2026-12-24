module gf16(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg signed [31:0] q1, output reg signed [32:0] q2, output reg signed [12:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input signed [2:0] y); reg [8:0] t; t = byte'((g &&  s3) ==  'hf9 ? ~& (~| 'h7)	:  s3); case (c) 4'd12: begin begin if ((~| // y + z
  8'd73 ||  h) ===  (h ~^  h[17:17] ^~   + d ? PI :  g ===  d)) begin t[3] =  ($unsigned(a *  a) ===  g) >=  h[8:5]; end else begin t -= ({g, s3} ? h <  f :  & /* x */ t[5:3]) ? t5'(y) :  g |  x
*  (h[24:4]	*  d); end end case (e[1:0] + 1) 4: begin t[8:0] >>= ~& e; end 1: begin casez (d[7:5]) -2: begin t =  9'b1100000; t =  $signed(33'sh1b74b8464); end 3'b??0: begin t[6:6] =  ((c |  k) >>  k[c +: 4]) * 
      ~^ b
      /  4; end 3'b1?1: begin t ^= {PU, 3'(c <<<  0), PS}; t =  (h[21:5] !=  {2{g}}) <<  8; end 3'd1: begin t[7:7] =  s3
? (h+  t >>  5) -  ($signed(t[4]) >=  8'd204) :  x ? ^ f[10:10] :  c[c[1:0]] !=  (g // y + z
  ? 33'd3729736593 :  s3); end default: begin t =  k[38:25] ? 'ha1 :  b; end endcase end default: begin t =  $signed(s3[2:1]) ~^  c  %  3; t <<= y == 	k; end endcase end -1: begin t =   (b ? g :  {x, d[4:0], 11'(f[10:2])}) ? x==  byte'(k):  17; end 4'd1: begin t[8:6] *= 17; t =  & (a inside {1, [5:53]}); end endcase f0 = x; endfunction
  function automatic [3:0] f1(input [10:0] x, input signed [2:0] y); reg [15:0] t; t = (k <=  g ^~  e) >>  1; t =  x <<<  5 ===  (~^ (b ===  t[7:6]) != 
      t); case ({a, b}) 3'd1, 0: begin case (d[7:5]) 3: begin t >>>= ~| 7; begin if (32'd624982318 >>>  s3 >>  2) begin t =  b <=  ~ {PU, PU}; t >>= ~&(h===  (s3 ? e[0] :  h /  5)); end else begin t =  e > 
! a; end end end 1: begin t[2] =  g[14:14] %  16; t =  $unsigned(b ^~  c[2:1]); end default: begin begin if (2'sh0 <=  c) begin t =  byte'(~| s3 ? ^ 16'd56067 ^  a
      :   $unsigned(c &  x)); t =  e[1] inside {5, [3:55]}; end end end endcase end default: begin t[15:15] =  (x -  k <<<  s3) -  k[16:0]*  x ~^  h[d[4:0]]; end endcase f1 = b	+  ~^ c[3:3] &  (g<< 
6 &&  {x, PS, 1'(s3[2:0])}); endfunction
  reg [7:0] w0; always_comb begin w0 = e %  16 < 
h[d[2:0] +: 2]; w0 =  c[3:0]; w0 =  c[c[1:0]]>>>  2; end
  always @(posedge clk) q0 <= w0;
  reg signed [7:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[d[2:0]][3:0] <= 1; if (b) m1[d[2:0]][7:4] <= a ? b  /  2 -  (c >  4'd10 +  h) // y + z
  :  b; end q1 <= m1[h[2:0]] >>> 1; end
  always @(posedge clk) begin : b2 automatic logic [11:0] t2_0 = $unsigned(b *  9'(g)) ? f[c +: 1] :  ~& (~^ s3 ? c :  f1(e, s3)); automatic integer t2_1 = g ===  k  ~^  {2{f}}; t2_1 =  w0 &  (w0  &&  // y + z
  s3) ? b >>>  1 :	 (s3[2:1] *  t2_1 ~^  33'b111001101011100110011010101111101) >>> 7; t2_0[4] =  32'b10111000110001001100100110001011 +  {s3}; begin if (- c) begin t2_1[29:25] =  $signed(g[d[3:0]]); begin if ({t2_0, g} %  5) begin t2_0 &= + (f[10:10] ? g :  s3[2]); t2_0 <<= ~ d; end else begin begin t2_1[0] ^= 20'($signed(~ b)); end casex (e[1:0] + 1) 3: begin t2_0[6:4] = // y + z
   k[34:4] >>>  2 <<< 
4 <<  1 <<  4; end 4: begin t2_1 =   b >>>  (a	? e :  w0); t2_1 -= ! ((f <<<  2<  t2_1[a +: 4]) %  1); end 2: begin t2_0 |= d; t2_1[29:8] >>>= d[6:6]; end default: begin t2_0[d[1:0] +: 2] *= (- a ? t2_1[0] /* x */ ? s3 :
       t2_1[a +: 4] :	 k !=  // y + z
  g) &&  e; t2_0 =
 & (f[6:3] ? h ~^  g :  b); end endcase end end end else begin casez (c[1:0]) -1: begin t2_1[4] &= g +  ({k, e, f[2:1]} ||  b); end 2'b?1: begin t2_1[23:22] =  (e <<< 1 <  (e[1:0]
      <<<  k[38:6] ||  t2_1)) <<<  7; end 2'd2: begin t2_0 -= $signed((t2_1 inside {1, [3:84]}) >>>  7); end 2'b1?: begin begin t2_0 =  20'(t2_0[10:6]) === 
(s3 &  h[c +: 3]); t2_1 =  s3 *  a /  4; end end default ; endcase begin if (k <=  ~| k ? c :  t2_0 >>>  0 ? byte'(w0[6:6]) &  // y + z
  a :  f0(c[1:1] <  f, b)) begin {t2_0, t2_1} &= d /  8; end end end end q2 <= {5'((w0[d[2:0] +: 2] |  a) /* x */ &  // y + z
  f0(s3, PN)), d[4], PS} ; end
  always @(negedge clk) q3 <= s3 inside {3, [3:53]} ==  (d[1] ===  g);
  reg [15:0] m4 [0:7]; always @(posedge clk) begin m4[d[2:0]] <= w0 inside {7, [1:55]}; q4 <= m4[c[2:0]] ; end
endmodule
