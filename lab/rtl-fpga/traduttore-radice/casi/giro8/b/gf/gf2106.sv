module gf2106(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [32:0] q1, output reg [3:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [69:0] w0; always_comb begin w0 = k >>>  6; case (d[7:5]) 4'd8, 3: begin w0 |= 4'd3 ^~  k ~^  c  ? k[29:27] >>  a >>  6 :  k; end 3'd2: begin w0 =  (h >=  h[26:9] <=  // y + z
  d) <<<  6; w0[c[1:0] +: 4] =  {2{k}}; end 0: begin begin if ($signed(h <<  5)) begin w0 |= w0[48:30]; end else begin w0[c[1:0] +: 2] >>= $unsigned(d[c[2:0]]); case ({a, b}) default: begin w0 =  $unsigned(~^ c) !=  g; w0 =  b; end -2: begin w0[52] =  c !=  h %  7; end -2: begin w0 =  $signed(a) >>> 9; end 3'd5, 1: begin w0[69:66] ^= f ==  a ^  s3 >=  a; end endcase end end w0[30:22] =  a; end default: begin begin if ((d ^  h >>  a)
      >=  (b |  + e)) begin w0 =  ~^ (d[6] %  7); casez (c) 4'b10?0: begin w0[c[1:0] +: 2] =  ^ c; end 4'b?0??: begin w0[64:43] =  $unsigned(a &&  k[38:38]) |  (c[c[1:0]]*  e ? 18 : // y + z
   s3 ^~  e); w0[67:3] >>= d
      << 	0; end default ; endcase end else begin w0[48:44] *= ~| k[37:31]; end end w0[61:30] =  e[d[7:5]]; end endcase w0 =  & h & h /* x */ -  b ? d ||  byte'(e[s3 +: 4]) :  $signed(c); end
  always @(posedge clk) q0 <= w0;
  reg [3:0] m1 [0:7]; always @(posedge clk) begin if (signed'(33'sh1e002cf39) >>>  9) m1[d[2:0]] <= {4{b}}; q1 <= m1[c[2:0]] + e; end
  reg [3:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[c[2:0]][1:0] <= 13; if (b) m2[c[2:0]][3:2] <= (s3 <<  5) // y + z
  /  2; end q2 <= m2[s3] + e; end
  always @(posedge clk) begin : b3 automatic logic [69:0] t3_0 = |
(e ===  a); automatic logic signed [7:0] t3_1 = 4'(w0 % 
1) >  d[0] <<<  6; automatic logic signed [31:0] t3_2 = 'h0 -  a; begin begin if ((w0 % 1==  s3) <   h) begin t3_1[7:7] =  t3_1 +  b; t3_0 |= k; end end begin if (d -  t3_1  >>>  w0) begin case (c[1:0]) -3: begin t3_2[d[1:0] +: 2] |= d; t3_2[29:16] |= (d ===  b) -  f; end 3'd7, 2: begin t3_1 =	 (c[1:1] <<  8 >>>  3) +  (g[d[2:0] +: 1] *  a <=  (t3_0 ^  t3_1[7:7])); t3_1 =  ~| g[7]; end -1: begin t3_2 <<= t3_2; end 0: begin t3_0 =   (w0 ==  (a	? h :  7)) *  c; end default: begin t3_1 ^= g ? s3:  d; t3_2 >>>= 1'sh0; end endcase end else begin casex ({a, b}) 2: begin t3_0[d[1:0] +: 2] =  t3_1 * 	(g[d[2:0] +: 2]
<=  g) ==  3'b100 >  b; t3_1 |= e; end 2'b11: begin t3_2 >>>= a; end endcase t3_1 =  {t3_2[23], 8'($unsigned(a)), w0} ===  (w0 >>  h ? PN :  f); end end t3_2 >>>= g %  // y + z
  16; end t3_2 =  ($signed(h)  ? PS ? f :  f : s3) + 
(e <= h[d[2:0] +: 1]); casez (s3) default: begin t3_0[64:42] += w0[a +: 4] ~^  s3; end -3: begin begin if (| (b ? h :  k) +  t3_0) begin case ({a, b}) default: begin t3_1 =  + (2'sh0 ||  (h ? t3_0 :  h)); t3_0[53:33] <<<= + (g !=  d  || 
k); end 0: begin t3_1 =  g; end 5: begin t3_0 =  ~|  a; end endcase begin if ($signed(t3_0[54] &&  h[25:25]) ? c
      :  ! (f[3:3] ? g :  d)) begin t3_2 *= (& f
& 	(b ? f :  b)) +  (15	<=  e[4:4] +  f); t3_1[4:3] =  ((f[4:1] ? b :  f) ^~  a) /  5; end end end end t3_2 <<<= t3_2 & 
e[2:0] /* x */ <<  8; end 4'd8, 3: begin t3_2 =  w0[42:18]; end 6: begin begin t3_1 =
 w0[a +: 3] ? t3_2 : // y + z
   k	<<  4; t3_0 >>>= e[1] /  4'sd5; begin t3_0[46] =   t3_1 ? (3'b10
!=  t3_2) >  {PU} :  {w0, PS}; t3_0 =  f[8:7] -  12 *  g[15:12]; t3_2 =  f[8]; end end t3_2 =  (w0 &  d || b) !=   (g
      |  s3); end endcase q3 <= $signed(signed'(k)) >  c %  2 ; end
endmodule
