module gf151(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output [7:0] q1, output reg [3:0] q2, output reg [63:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [3:0] x, input [2:0] y); reg signed [15:0] t; t = t ^  // y + z
  t; t[c[1:0] +: 4] =  unsigned'(t); if (h ~^  f %  2) return 5'sh11; return t; endfunction
  byte r0 = 0;
  always @(posedge clk) begin begin if (f) begin r0 <=  ~& ((b ? b :  c[2:2]) !=  a); end else begin case (e[1:0] + 1) default: begin begin if (e) begin r0[6:4] <=  ~ (7 &  d) !=  (^ k ? c :  e[s3]); r0 <=  (19 ^  c) >  0 ^  (b // y + z
  ? g[8] :   5'sh10 <<<  5); end else begin r0 <=  a; r0[6:4] <=  - // y + z
  a !=  ($signed(s3) &  (c ? c :  f)); end end r0 <=
       a ^~  g; end 0: begin r0 <=  $unsigned(d); r0 <=  h[28:19] % 
      1; end endcase case (s3) -3: begin r0[0:0] <=  s3 &  PI >  k ~^  f0($unsigned(s3), 33'd7797106112 /  5'd9); begin if (d ? & k[20:16] :
       s3[2:0]) begin r0[4:0] <=  {g, c}; r0 <=  g; end end end -1: begin r0 <=  c /* x */ ^~ 	f +  (d ==  b); end default: begin r0[5] <=  ^ (d /* x */ &&  19); case (d[7:5])  -2: begin r0[6:1] <=  b; r0[7:4] <=  k ~^  b |  // y + z
  k <=   c; end 3'd0: begin r0[6:6] <=  (k[39:38] >   b) >>>  6; r0 <=	 ~ (s3 ? c <<<  0 :  e <<  g); end 4'd6, 3: begin r0 <=
       ((a |  b) ^~  (k ? c :  b)) >=  (k[d[2:0] +: 4] &  ~ k); end endcase end endcase end end q0 <= r0 ^ d; end
  wire signed [19:0] w1 = d[s3 +: 1];
  assign q1 = e <<  b
&  r0 *  h[1];
  always @(posedge clk) begin : b2 automatic logic [69:0] t2_0 = g ? d :  2'b0 *  b >  (r0[3:0] ? r0[a +: 3] :  g[d[2:0] +: 4]); automatic logic signed [47:0] t2_1 = b ^~  f[d[2:0] +: 4]	>  f; begin if (~| (^ s3 !=  PU)) begin t2_0 =  t2_0 ^~  (e &&  19); end else begin begin t2_1 ^= e <<< 
3 /* x */ >>  8; casex (c) -2: begin t2_1[8] >>>= $signed(d) ||  s3[0:0]; t2_1[37:18] |= (w1 ^~  w1[c +: 3]) >  t2_0 ||  9'b101110101; end 4'b?01?: begin t2_0 =  h[25:14] >=  ((4'd2
? 16'b1100100000101000
:
 g) !=  ('h6b433328 !=  c)); t2_0 =  {w1, 8'(f), w1} ^~  $signed(h) >=  & b; end default ; endcase begin t2_0[3] =  $unsigned(e); t2_0 =  c; t2_0 -= 11; end end end end t2_1[26:9] += g *  a %  7 ^  (t2_0 ~^  e[6:6]); t2_0[67:66] =  t2_0[54:50] <  + '0; q2 <= ((5'sh19 <<<  3) - f %  3'sd2) *  b ; end
  always @(negedge clk) q3 <= (g[c] &  c) *  e[2:1];
  always @(posedge clk) begin : b4 automatic logic [7:0] t4_0 = {r0, PU}; case (e[1:0] + 1) 0: begin case (e[1:0] + 1) default: begin begin if ((c ? w1 :  e) >>> 
(w1 >=  b) >>>  9) begin t4_0 = // y + z
   r0[d[7:5]] >=  (s3 ? g :  7) -  c[3]; t4_0 =  {PS, e, g}; end else begin t4_0[5] >>>= d; t4_0 >>>= ~ r0 >=  s3[0] >>  w1[c +: 2] ? b :  k +  s3[2:2] &  c <=  a; end end end 4: begin begin if (- (e &&  4 // y + z
  <  k)) begin t4_0 <<= h; end else begin t4_0[7:7] >>>= s3; t4_0[5] *= | (- b) ? ~^ e :	 (d[6:3] ? a : // y + z
   b) +  g; end end end endcase t4_0 =  int'(t4_0 %  16); end 3: begin begin if ((e ===  4'd14) <=  r0 ? r0 :  a) begin begin if (f &  a) begin t4_0 =  c ||  a -  (16 -  /* x */ a); end end end else begin begin t4_0 =  ~ ((c[c[1:0]] >>>  0) *  f); t4_0[7:4] =  ~&
$signed(a) <<<  0; end begin if (e) begin t4_0 |= r0[6:6] >>> 
(unsigned'(d) ? k :  t4_0); end else begin t4_0[2:2] =  t4_0 -  (s3 |  'he6) ===  (d ===  a); end end end end begin t4_0 >>>= 9'(d ^  h); end end default: begin case ({a, b}) 3'd1, 2: begin begin if (t4_0) begin t4_0 =  {c, k[d[2:0] +: 1], e}; end end end 2'd3: begin t4_0[4:1] -= b; end 4: begin begin if (a *  c <<<  ~& r0) begin t4_0[5:4] >>= c[3] -  w1[17:11] -  b |  w1[17] >>  6 <<<  5; t4_0 =  4'sh8 | 
f[12:1] >>  a >=  a; end else begin t4_0[d[1:0] +: 1] = /* x */  {7'(& s3), c, t4_0[c +: 3]} - 
PN; t4_0 =  {r0} >  e[1:0]; end end end default: begin t4_0[4:4] <<= d >=  k[39:39] ===  (r0[7:7] ^~  b) %  2; t4_0 =  (16'b100101100111010 >= 
      e ? b
? r0 :  e :  PU) %  8; end endcase casex (c) default: begin t4_0 <<= g %  5'd9; t4_0 =
       b; end 5'd20, 0: begin t4_0[7:3] =  t4_0[7:3]; t4_0 <<= t4_0; end endcase end endcase begin if (d >>  3) begin t4_0 =  (b ^~  b) >=  r0 &  k <=  d; end else begin casex (c) 4'b??0?: begin t4_0 >>= -  (d >>>  g) ? 1'd0 /* x */ :  e[2:2]; end 4'b?x11: begin t4_0 =  s3 != 
      ~| (PN ? w1 :  t4_0); begin t4_0[7:7] =  b; end end default: begin t4_0[7:5] *= b; end endcase t4_0 -= {h, PU, r0[a +: 1]}; end end t4_0 =  k[32:29]; q4 <= w1 ; end
endmodule
