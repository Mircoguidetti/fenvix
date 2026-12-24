module gf1026(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output [0:0] q1, output reg [7:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [3:0] x, input [7:0] y); reg [8:0] t; t = $unsigned(e[2:1]) <<  8; t >>>= {4'(f), s3}; case ({a, b}) -2: begin begin begin if (f %  2 ? c /  4'sd5 <<  9 :  b) begin t <<<= (d[d[2:0] +: 4]  >  'h6)  >>  1  <<<  7; t =  y; end end end begin if ({4'(a), f[11:11]}) begin t += t[c +: 1] -  a !=  (a	~^  h >=  x); end end end default: begin casex ({a, b}) default ; 2'b1?: begin t =  t; end endcase end endcase t =  11 <  b >= 
b !=  $signed(~& g); if ({PU} ^  e) return k >=  (s3 &  y[7:7] |  d[a +: 3] ===  x[3]); return t; endfunction
  int unsigned r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else r0 <=  '1 >>>  (s3 /* x */ !=  + g[6:0]);
  always @(posedge clk) q0 <= r0;
  wire [19:0] w1 = d >>>  d[6:6] <<<  2 <<<  2;
  assign q1 = a  !=  // y + z
  d[s3 +: 1];
  always @(posedge clk) begin : b2 automatic logic [7:0] t2_0 = ~& h -  (k ? k[29:27]:  a) ^~  $signed(h /* x */ -  5); automatic int unsigned t2_1 = 3 /  8; t2_0 -= k[c +: 1]; t2_0 =  b; case ({a, b}) -3: begin t2_1[15] =  byte'(w1 ||  c) <  (t2_1
      !=  w1[8:5] >>  4); t2_0 =  ~ (t2_1 <  t2_1); end 2: begin t2_0[7:2] >>>= (t2_0 ? r0[g[4:0]] :  e) >= k /  4; end -2: begin t2_0 =  e ^  k[s3 +: 3]	>=  t2_1[c +: 2]; end 3'd5, 1: begin t2_0 =  f0({t2_1}, k); begin if (^ (k[39:39] ? a  : // y + z
   w1)) begin t2_0[d[1:0] +: 3] ^= k /  16; casez (c[1:0]) 2'b??: begin t2_0 =  (b ? g[c] :  f0(s3[1:0], b)) <=  b; t2_0 <<<= k ? {w1, w1}
      : PS &&  r0; end 3'd7, 1: begin t2_0 = /* x */  6 ? {4{t2_0}} !=  t2_1 :  c; end 2'b1?: begin t2_1 =  $signed(b) >  c &&  9'd294; t2_1 -= t2_0; end default: begin t2_0 =  b &&  unsigned'(b) ^  t5'(e[c +: 4]); t2_1 =  d[1]; end endcase end else begin t2_0[4:3] =  t2_1 ? s3:  t2_0[5:5] %  3; t2_1 >>= r0 <=  5'd12 /  1; end end end default: begin t2_1[16:13] &= ~| (r0 <  k) & 	t2_0 <<< 	6; end endcase casez (c[1:0]) 2'b11: begin begin if (|  5'd16 &&  (r0 ? w1 :  d
      -  s3[1:1])) begin begin t2_0[c[1:0] +: 3] =
       c -  ~| (3'd0 >  d); t2_0 += ~^ (^ d); t2_0 <<<= d[a +: 1]; end end end end default: begin begin if (| e) begin t2_1[c[1:0] +: 3] =  b; end else begin t2_0[c[1:0] +: 3] =  signed'(r0 ? c :  t2_0[6:6] ^~ 
      t2_0); casez (e[1:0] + 1) 2: begin t2_1 <<<= (w1 >>>  2 ==  t2_0) <<  (r0[19:5] >=  s3[1]); t2_1 &= c; end 1: begin t2_1 =  a <<<  e; end 0: begin t2_0[7:7] =   t2_1 /  7 &&  ^g[8] ~^  b <  h; end default: begin t2_1 =  c!=  (b |  (h[22:17] ? k[2:0] :
       t2_0)); end endcase end end t2_1[23:23] =  e; end endcase q2 <= $signed(t2_0 ===  $unsigned(PI)) ; end
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = {5'(d)} *  s3; automatic logic [7:0] t3_1 = h /* x */ |  b; case (s3) 7: begin t3_0 =  ^ a |  k[38:31]; end default: begin begin if (- w1 <<  8) begin t3_0 = // y + z
   (f[9] &&  t3_0[s3]) <<  6; t3_1[3] |= t3_0[c[2:0]] >  (b &&  d[7:2] ^~  3'sh2); end else begin t3_1 =  f0(k *  (a  ? w1 :  g), e /  4'sd5 >>  0); end end end endcase case (e[1:0] + 1) 3: begin begin t3_1 =  b >>  4 >> 1; casex ({a, b}) 2'bx1: begin t3_0 -= ~| 4'(s3); t3_1[4] = // y + z
   d %  1; end 2'd2: begin t3_0[c[1:0] +: 2] =   b^~  f0(16, t3_0[7]) ? f :  b >>>  5; end 2'bx0: begin t3_0 =  a * 
((k[35:17] ? w1  :  33'sh19672e45e) // y + z
  ^~  w1[19:16]); t3_0 =  {b, 2'((f >=  c) + 	e[5:3])}; end default: begin t3_1 >>>= s3 %  5; t3_1[2:2] *= {PS} ? d[5:5] :  g >  (c ^~  r0); end endcase end end 4: begin casez ({a, b}) 2'b?0: begin begin if ({2'(e[s3]), f[9:3]}) begin t3_1 =  (t3_1 && 	e) %  1; end else begin t3_1 <<= t3_1
      -  h[22:20] <<  9 |  16'd51095 /  5; end end end -3: begin begin if (t3_1) begin t3_0 = /* x */  h ? h[28:28] :  c /* x */ -  (b >  t3_1); t3_0 =  (w1 ||  (g ? d[6:4] :  b)) <=  (+	20 == 
{PU, PS, g}); end end t3_0 &= f >>>  3; end 2'b?0: begin begin t3_0 =  $unsigned({h, t3_0, c}); t3_1 =  {b}; end t3_1 =  {r0, g}; end 2'b00: begin case (c) 5'd19, 3: begin t3_0 =  e[7:5]; end default: begin t3_0 &= h -  (c ? 9'(32'd2752226498) :  g ||  f); end endcase t3_1[d[1:0] +: 1] |= | (t3_0 === 
      (c[0] ? c :  c)); end endcase begin if (t3_0) begin begin if (^ b) begin t3_0 = // y + z
   5 &&  {4{r0}} ? ~^ 3'b10	: 'h5 <  (h[d[2:0] +: 3] ^~  f); t3_1[6:6] =  {s3[2:1], 7'($signed(c)), 10'(t3_1)}; end end end end end 2: begin casez (c[1:0]) default: begin casez ({a, b}) 2'b01: begin t3_0 =  a %  4; end 2'd1: begin t3_1 &= t3_1 /  3'sd2; t3_0 = f >   b; end 2'b??: begin t3_1 -= ~|	(3'b111 %  4'sd5) <<<  9; t3_1 =  f; end 2'd2: begin t3_1[7:6] <<= g |  {d}>=  s3; end default: begin t3_1[4:2] =  (g &&  g) %  3'sd2; end endcase end 2'b01: begin t3_0 -= s3 ===  (t3_1 // y + z
  ~^  c) // y + z
  >=  d; begin t3_1 &= d >>>  1; t3_1 =  {12'((b ? s3 :  f)
      <  d <<  // y + z
  8)}; t3_0 ^= ($signed(e) || 	{b, w1, PU}) <<  (k ~^ a | 
d[6:6]); end end 2'b??: begin t3_0 -= 14 >>>  8'sh8e; begin if (h) begin t3_1[4] =  r0 -  k[9]	<  (k >  h == h +  k); t3_1[6:6] =
 (e ? a :  e) *  (s3 /  4)
? w1 :  2'd2/  2; end else begin t3_0 =  $signed(w1[17:15] >=  (w1 >  w1[16:16])); end end end 2'b11: begin t3_1 =  w1 <  a <=  {2'(g), t3_0[3]}; end endcase t3_1 >>= ~| (+ t3_1) !=  /* x */ 8'b10101011; end 4: begin t3_0[4:3] =  $unsigned(k[a +: 3] <<<  2); end endcase q3 <= ~| (- 3'd1 ||  t3_0[3:3] +  a) ; end
endmodule
