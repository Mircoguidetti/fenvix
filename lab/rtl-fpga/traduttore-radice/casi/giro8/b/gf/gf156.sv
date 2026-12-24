module gf156(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [63:0] q1, output reg [12:0] q2, output reg [3:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic signed [0:0] t0_0 = $signed(g &&  b) |  {f, k}; automatic logic signed [11:0] t0_1 = c; automatic int unsigned t0_2 = (s3[0:0] ? k :  k >=   s3) <<<  0; begin case (e[1:0] + 1) 2: begin t0_2 =
 t0_2; begin if (c) begin t0_0 |= d[1] *  g >=  e <<<  (h |  PU); t0_1[c[1:0] +: 4] =  $signed(+ f >=  h); end else begin t0_1 >>>= 'h1 ? h &  (s3 &&  a)
:  e; end end end default: begin case (c[1:0]) 3'd6, 0: begin t0_0 =  f[11:9]; end 3'd4, 0: begin t0_2[16] >>= a ~^  t0_1 /  4 <<<  3; t0_0 =  (+ /* x */ g ==  (t0_2 ^  a))  >=  (t0_2 ~^  (c ? f :  e)); end -2: begin t0_2 =  d; t0_2[31:29] =  s3 |  a &&  (& t0_0 ? g %  7 :  a); end default: begin t0_1 =  1'b1 >>>  (c ? s3 :  a) %  // y + z
  2; t0_1 =  {t0_1, 1'(b ||  t0_2), t0_2} &&  // y + z
  - b; end endcase end endcase begin if ((d ~^  &	f)
/  1) begin t0_0 =  e; begin if (h) begin t0_0 =  b >=  (b || 	d) >=  e; end else begin t0_1 =
 e >=  e ==  -
      16; t0_0 =  (e !=  k	&&  t0_0) >>>  5; end end end else begin begin if (k[a +: 2] ||  d[s3 +: 1]) begin t0_0 =  s3 *  t0_0; t0_0 >>= d -  2 /* x */ ^  t0_2 ? e[d[2:0] +: 4]&& 	e[7:1] : // y + z
   {d, 11'(e), t0_1}; end else begin t0_2[28:21] <<<= {t0_1[c +: 4], d}; end end end end end begin if (a %  1) begin begin if (s3) begin t0_2[6] =  $signed((b  !=  f[3:1]) <<<  5); t0_2[0] =
 (4'(4) <<  b) %  5'd9; end else begin begin if ($signed(t0_2) <=  9'(k) ? e && 
t0_0 ? t0_1 :
 f :  t0_0 %  4 // y + z
  >   4'b1011) begin t0_2 =  (33'd3472862499 ? 9 :  b) ^  t0_2 ^  (b <<<  3 ~^  {h}); t0_1[9:9] = h +  (g ? g[c] :  b) *  (e ==  f[s3 +: 4]); end else begin t0_0 *= g >>>  6 <  (g <=  f); t0_0 =  $signed(t0_2 >=  t0_0)
? k :  unsigned'(k[35:25]); end end case (e[1:0] + 1) 4: begin t0_1[5:1] >>>= ^ (d>>  1 ? | k[37:20] :  t0_0); end 4: begin t0_0 =  h	-  a; end 0: begin t0_1 ^= c +  k&&  t0_1; t0_2 -= t0_1 &&  {8'(f[7:2]), h}; end 0: begin t0_2 =  $unsigned(8'shfe); t0_2 =  $signed(- g[d[2:0] +: 3]); end default: begin t0_1 =  d; t0_1 =	 $signed(20 ? 33'shc9c5a0d8 // y + z
  :  f) ? 9
:  a; end endcase end end t0_1[4] =
       - b  ===  (k[13] <  PS ||  e); end end t0_1[6] =  (k ~^  a) *  g ? f :  t0_1 ? a :  a &  3'd3; q0 <= 16'sh3c44 ; end
  always @(posedge clk) begin : b1 automatic logic [30:0] t1_0 = s3; automatic logic [47:0] t1_1 = c <  h >>>  3? 1  >>>  3 :  b; automatic logic [69:0] t1_2 = (k ? f[11:6] :  e <<  4) -   (g ? s3 :  c) %  2; begin t1_0 -= (b |  s3) +  (e[6:6] ^~  e[7:7]) ^  c[2:2]*  5'sh10; end t1_0[26] =  unsigned'((f ===  // y + z
  t1_0)  <<<  7); q1 <= {e, PS, d} ; end
  reg signed [30:0] w2; always_comb begin w2 = e[3:1]; w2 =  $signed('h0); end
  always @(posedge clk) q2 <= w2;
  logic [0:0] w3; always @(*) begin w3 = e; begin w3 ^= - (a |  w2 ==  f); end begin if (- w3 -  (s3 ===  b) >>>  3) begin w3 =  d; end else begin casez (d[7:5]) 3'b110: begin w3 -= {10'(b &&  $unsigned('h14)), g}; casex (c[1:0]) 2'b??: begin w3 =  $unsigned(~^ 20); end 2'b1x: begin w3 |= w2[d[2:0] +: 3]; end default: begin w3 |= a ||  /* x */ b; w3 =  a %  5'd9; end endcase end 3'b111: begin w3 =  g; end 3'b?11: begin begin if (e ^~  s3 ==  3'b10) begin w3 *= {12'(b !=  g -  d[7:5])}; end else begin w3 =  g[s3 +: 1]; end end end default: begin case (d[7:5]) 3'd0: begin w3 =  a ==  (a ~^  e) !=  /* x */ a; w3 &= ~& (g-  (PI <  d)); end 4'd13, 2: begin w3 =  t5'(e); end 0: begin w3 =  w3 ||  // y + z
  c /  16; w3 >>>= (t5'(a)	>=  (w3 ~^  w3)) +  (f &  h[26:23] -  b); end default: begin w3 <<<= ~& (w2 ? k[19] :  d) <<  (c[2:0] !=  d[0] >=  a); w3 =  $unsigned(k /* x */ |  d); end endcase end endcase begin if (w2) begin casex ({a, b}) 2'b?0: begin w3 =  c; end 2'b??: begin w3 ^= $signed(c ===  33'd1928883607) ^  b /  4; end 2'b??: begin w3 <<<= 20'(a); end default ; endcase begin if (c <<<  w3) begin w3 =  (w3 ? ^ // y + z
  g[7:6] :  k[25:14])||  - w2[13:8]; w3 |= a; end end end else begin begin if (& f |  s3) begin w3 =  {PU, 1'(| /* x */ '1)}; w3 =  (b ||  w2) <   ($unsigned(w2[8])	? k :  c); end else begin w3 =  c; w3 =  signed'('0 <= w2[c +: 4])	? int'(PN)  :
       (a ===  8'd35) >  h; end end begin w3 += s3; end end end end end end
  always @(posedge clk) q3 <= w3;
  logic [31:0] w4; always_comb begin w4 = k; w4 =
 b <<  f; casez (d[7:5]) 3'b010: begin w4 >>= 9'd170; end 3'b111: begin begin if ($unsigned(s3) <<  (4'd13 &&  {PU, g})) begin casez (e[1:0] + 1) 0: begin w4 =
 w4[g[4:0]] %  8 ? g >=  a :  b <<<  9'd431; w4[c[1:0] +: 4] =  3'sh6; end default: begin w4[19:1] += (a // y + z
  ~^  w3) *  (w4[16] <  w4); w4 = /* x */  g <<< 
4 ^~  d != 
      c[3:3]; end endcase end else begin w4[26] <<= (h[g[4:0]]
      ? w3 :  g) ^  PI
      || 
      5'd11  <<  2; case (e[1:0] + 1) 2: begin w4[d[1:0] +: 3] =  c % 
      2 *  (c ===  w2[10:10]); end default: begin w4 = /* x */  f <  f[10:10]; w4 =  byte'(k); end endcase end end casez (c) default: begin w4 =  (s3  ? b ===  PS :  4'b10) >>>  4; begin w4[21] =  (s3 &  f[10:2])
>>  (4 ^  h) /  5; w4[d[1:0] +: 4] -= w2[18:5] +  PI ==  |
      w3 &&  h[d[4:0]]; w4 =  k[38:37]; end end 4'b?0?0: begin w4[d[1:0] +: 3] =  20'(d <<<  1); w4[4] &= f >>>  4 ~^  w4; end 4'b1??1: begin begin if (d<  (~& '0 &  s3[0:0])) begin w4[c[1:0] +: 2] =  ~| (+ s3); end end end 4'b11?1: begin w4 =  {3{PU}} >=  ~^ (f[7:6] <<<  8); begin w4 &= a; w4[23:3] =  s3; end end endcase end 3'b?01: begin w4 =  d +   (k <<  3); end 3'b000: begin w4 =  ~& // y + z
  (h ? c :  s3); end default: begin begin if (s3 +  h[26:16]
<=  (a &  a)) begin w4 ^= w2; end else begin begin if (4'sh6 >  h &&  (a ||  w4 %  5'd9)) begin w4 =  a; end else begin w4[17:16] |= 32'd3969298234 -  (w4 ? e[4:4] :  d)  ? {1'(3'd3)}
      ==  s3 :  b // y + z
  ? c -  d :  f; end end w4 =  h ^  w3 >>  1; end end end endcase end
  always @(posedge clk) q4 <= w4;
endmodule
