module gf1179(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [0:0] q1, output reg [31:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [7:0] x, input [7:0] y); reg signed [8:0] t; t = g[15] >>>  2 <=  (c <=  a); casez ({a, b}) 2'b11: begin t[8:6] =  $unsigned(e[c[2:0]] + 
      s3[1:1] <<<  /* x */ h); end 2'b?0: begin begin t =  e; end t =  f; end endcase f0 = t[7:2] // y + z
  *  a ~^  t; endfunction
  function automatic signed [3:0] f1(input signed [7:0] x, input signed [2:0] y); reg [8:0] t; t = 16  *  /* x */ y; t[8:8] -= + {x}; begin if (! e) begin t =  {1{x}}; begin if (!s3 >>  1) begin t[4:4] =  k; t =  $unsigned(g ||  a); end else begin begin if (16'sh462e >  ((c ? a :  s3[2:2]) <  (e ? PI :  7))) begin t[5] *= {3'(19)} <<  e[7:6] %  1 &&  x[2:2]; end else begin t =  f >>  a  >=  (c  <  t[7:4] <=  (e[s3 +: 4] ? 9 :  y)); t[1] =  | (c <<<  5); end end end end end else begin case (e[1:0] + 1) 3: begin case (c[1:0]) 3'd3, 2: begin t =  h<<  6 & 
      c /  8; t =  ~ (x[7:7] *  c / 4'sd5); end default ; endcase begin if (5'd2 >  (e <  h) >= 
~^ (b!=  c)) begin t[7:0] =  (4'(x) ? g :  f[8:7] ? b :  c) >>  6; t[5:3] =  c <  // y + z
  t[4:3]; end end end default: begin t =   (x ||  h <<  3) -  (k[30:26] /* x */ ^  g); t =  20'('0) >>  4; end endcase end end f1 = $signed('hc0); endfunction
  always @(posedge clk) begin : b0 automatic t5 t0_0 = e[6:3]; automatic logic signed [11:0] t0_1 = b ? 4 :  9'($signed(c)); automatic logic [11:0] t0_2 = (k[19:19] ^  c) >=  g &  1'sh1; begin if ({f, f[9:5]} >>  /* x */ 4) begin t0_2[9] += (t0_0 <  (9'b110010111
      ~^  13)) >>>  t0_2; t0_2 |= c; end else begin begin if (&  a) begin t0_2 =  $signed(c); t0_1[c[1:0] +: 2] =  & /* x */ k[32:31]; end else begin t0_1[1] =  a	? k :  g; end end t0_0[3:3] =  f; end end t0_1 =  h -  s3; q0 <= f1(k[27:21], b) ; end
  reg signed [2:0] r1 = 0;
  always @(posedge clk) begin begin begin if (f <<<  5 &&  $signed(d[6] >=  g)) begin begin if ({k, 11'(d ? b :  e[7:7] <<<  0), 7'(d[c[2:0]])}) begin r1 <=  c[c[1:0]] /  16; end else begin r1 <=  ~| b; end end begin r1 <=  d <<<  4 ==  {s3}; end end end case (c[1:0])  6: begin begin if (e) begin r1 <=  h[s3 +: 3]; r1 <=  b; end end end 2'd1: begin begin if (unsigned'(e >=  c)) begin r1 <=  d[4:4] %  8 !=   (f ==  g[d[3:0]]); end end r1 <=  d[a +: 2]
<<<  8; end 3'd3, 0: begin r1 <=  b ? ~| d +  /* x */ c[1:0] /* x */ :  ^ (h ~^  b); case (c) 4: begin r1 <=  $signed(f); r1 <=  e[6:6] >  (s3 <=  /* x */ a <  a); end -1: begin r1 <=  s3 ==  {a}; r1 <=  c; end -3: begin r1 <=  f; r1 <=  g[11:11] ===  (h[9] ? h :  k[a +: 1] ==  e); end -3: begin r1 <=  ~ (e ==  /* x */ k[d[2:0] +: 3] /  2); end endcase end endcase begin if (f
      +  &
g[15:5] |  s3[2:2]) begin r1 <=  + g ? a
:  k[a +: 2]; begin if (a &  $signed(a /  8)) begin r1[2:2] <=  h >  k; r1[1:1] <=  (f[11:5] !=  k ^~  e) +  f; end else begin r1[1:0] <=  $signed(a <=  h <=  b /   4'sd5); r1 <=  f; end end end else begin casez (c[1:0]) default: begin r1 <=  f; end 3'd6, 3: begin r1[0:0] <=  13 %  1; end 2'b01: begin r1 <=  s3[2] |  c; end endcase end end end q1 <= r1 ^ d; end
  always @(posedge clk) begin : b2 automatic logic [47:0] t2_0 = (5'sh6 <  7 ==  b) >>>  g %  3'sd2; automatic bit signed [9:0] t2_1 = e ? f1(s3[1:1], h +  e) :  ~ (^ s3); automatic logic [47:0] t2_2 = r1 ? f :  h; begin if ((t2_1[c +: 3] ===  (c ? c :   32'd3257042190)) <<<  // y + z
  3) begin t2_2[47:46] =  g %  1 &&  a *  (2'sh1 ^~  b); end else begin begin begin t2_2 =
 PI ^  (t2_1[6:6] |  c) !=  e
>  b; t2_2[14] =  (t2_2[a +: 1] >>  3) // y + z
  +  t2_2 ? t2_1 :  {t2_0, PU, 8'(2'd1)}; end end end end casex (c) 4'd4: begin t2_1 =  3'sh2 -  k ? e >=  18 :  (e[6:2] >>>  // y + z
  0) +  0; t2_1[4:2] >>>= ~| (9'd39 >=  '0) == f; end -1: begin begin if (f1(f, b) ~^  k /  5) begin t2_0 =  f0(16'd29816, ^ s3) >>>  8; end else begin t2_1[7:5] =  &
(t2_0
===  f[4]); t2_0[47:31] -= {s3[2:2], t2_1}; end end end 4'bx??0: begin t2_1 ^= ^	byte'(b <<< 
      9); end 4'b?0x?: begin t2_1[6:3] =  8'sh2b; end default: begin t2_1 =  -
(a %  16); end endcase t2_1 <<= PN
? {PU, PU} :  e &&  d ^  d; t2_0 =  8
      !=  (b /* x */ ^  g); q2 <= ~& (t2_0 <<< 
3) ; end
  logic [7:0] w3; always_comb begin w3 = f ||  g ? {11'(33'b100010101001111011100110110110011&  h), e, r1} :  $unsigned(g !=  h); case ({a, b}) 1: begin w3 += (f *  b ? w3 :  r1[0:0]) >= 
      (f <=  r1 <=  c); end -3: begin begin if (~& d) begin begin if (g) begin w3[7:3] -= ~&	(PN ^ 20 ? g <= 
b :  s3); w3[d[1:0] +: 1] =  k; end else begin w3 <<= (c[2:2] &  r1) >>  d ==  f1(d, f1(s3, a)); end end end else begin w3[7:5] =  e // y + z
  <<  0; casez (e[1:0] + 1) 0: begin w3 <<= ($unsigned(b) ? b :  r1 *  b)
^~  f1(a, d[a +: 1]) ==  d; w3[7:1] =  (c <<  // y + z
  5) /  8; end 1: begin w3 =  ~& (f[5] % 
      8); end 4: begin w3[7] =  4 /  4; end default: begin w3[7:7] -= ((f ? d : s3)	===  {r1[1], g}) >>>  9; w3[3] >>>= w3; end endcase end end w3 =  ~^ signed'(d) ===  e; end default: begin w3 >>>= + c; end endcase end
  always @(posedge clk) q3 <= w3;
endmodule
