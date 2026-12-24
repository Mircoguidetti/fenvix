module gf28(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [7:0] q1, output reg signed [12:0] q2, output reg [32:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input signed [7:0] y); reg [4:0] t; t = (x !=  t) *  ((e[5:1] ? f
:  f) ? y :   g
      <=  2'd3)
^  (d^~  (a |  b)); begin if (c &&  PI <<<  4) begin begin if ((e ==  t) <<  2) begin t[1:1] =  h || 
      h; casez (c) -2: begin t =  d; end default ; endcase end else begin t[1:1] =  g ==  $signed(9'b1000110 ==  f[12:12] *  a); begin if (f[12:12]) begin t >>>= k >  t; t[3:3] <<= {x, y}; end else begin t[0] *= y; end end end end begin if (- (e ? d ^  k :  f[6:2])) begin begin if ({8'(h), k, 7'((s3 ^ 
~ 33'd6401142842) -  (t -  f[8:4]))}) begin t[3] <<<= ((c ? c[3:2] :  g) >>  (c
      ^  k)) %  7 ? h inside {5, [3:57]}  :  d ~^  1'd1 >  c || 
      f[6:6]; end else begin t[3:3] *= & (f[8] <<  4); end end t ^= y; end end end end begin casex (d[7:5]) 3: begin case (s3) 3'd2: begin t &= ~ (y *  y -  x) >=  ({x, x} &  | y); end 4'd9, 2: begin t =  ((1'b0 ? g :  e[1:0]) ^~  g[14]
      !=  h) -  (t ? e:  e) |  b <<<  h; end endcase end 3'b001: begin t[3] =  s3 <  ~| b; t >>= c inside {2, [3:44]}; end 4'd7, 0: begin t >>>= t inside {4, [3:7]}; t[4:3] =  ((g	^  b<<<   1) >>  5) // y + z
  +  (b &&  e); end default: begin case (d[7:5]) default: begin t &= - k; t =  a & x; end 3'd3: begin t =  g >  (~| k[39:39] >=  ~& 'hc3) ||  - h ~^  (f inside {2, [0:21]}) /  (b +  g); t |= (a &&  k) ^  5'd23 <  33'd5679099786 ==  9 ? ('h5 >>>  t) +  (s3 <=  /* x */ d) <<  d :  'h746c1131 <  {k, s3, h[a +: 4]}; end endcase t =  f[s3 +: 4]^~  c[0] -  s3 &&  d; end endcase begin begin if ({h, a, PS}) begin t =   $unsigned(c) ? byte'(c) >=  d :	 t[4:4] != (8 ~^  y); end else begin t =  ^ e[2:0]; end end begin if ((c inside {5, [5:6]}) %  5) begin t =
 (e~^  d >=  t <  h) /  4; end else begin t =  {4{b}} ? 9'sh181 :  t ? b ^~  (9'd275 &&  s3) :  ~| d ? b :  f[12:12]; t >>= a; end end end t =  (t ==  h[g[4:0]]) %  2 >>  5; end t >>= ((a ? h :  g) <= t) %  3 %  7; if (b	>>  t +  (c <=  c)) return ! (8'd33 >>  9&  8 ===  d); return t; endfunction
  function automatic [7:0] f1(input [10:0] x, input signed [2:0] y); reg signed [4:0] t; t = d ? 16'd1963 :  g; t[2:1] ^= k inside {4, [5:18]}; case (s3) -2: begin t =  c; case (e[1:0] + 1) 3: begin begin if (~& k &  20'(a >>>  c) /* x */ >>  // y + z
  ((c ~^  h) >=  b)) begin t =  (d ? PI :  a) /  2 ? h[30:11] :  s3[2:2]; end else begin t -= {PU, PS, PS}; end end begin t <<<= ({y, g} !=  k)  +  (f inside {3, [4:54]}); end end 2: begin t[3:3] =  32'sh9d1a35cc
      ~^  PI -  t; end default: begin t =  s3 ===  (h[25] ^~  h <<<  (t <<  3'd6)); t =	 ((s3 ~^  /* x */ c) > 	~ e ||  $signed(k)) <  (10 %  8 ^  y) >>  e; end endcase end 4'd8, 3: begin begin if (~& /* x */ x) begin begin t =  ((g <=  a  ? s3 : // y + z
   k) ? h[28:27] : // y + z
   k) &   k[c +: 4] !=  ($signed(a)
      ? ~ t[4:0]:  c); t[2:2] <<= t ||   g <  t
&&  16? f |  2 :  b; t =  & ($unsigned(12) >  a); end t >>>= (5'sh0 ||  c) <<  ~^ h ? | (18 &  a) >  (s3 ? y :  k) :  16; end end t = // y + z
   $signed(~^ (h ? f :  | 2)); end 4: begin t[2] &= (- (f ==  f) /* x */ ^~  (e ||  (e ? e :  g))) -  {y, d, x}; case (e[1:0] + 1) default ; 3: begin t |= ((c !=  5'd21) <  f===  $unsigned(f)) /  1; begin if (a +  ({1{k}} <<  6)) begin t =  f |  (x ? g :  5'sh3); t[4:4] = // y + z
   (f  >>>  9 ^  k ~^  e) !=  $signed(d); end end end 0: begin begin if ((k || 	x) >>> 9) begin t[0] =  $unsigned(d); end end end endcase end endcase f1 = h; endfunction
  integer w0; always @* begin w0 = (d >=  d &  $signed(b)) /  4; case (s3) 5: begin casez (d[7:5]) 3'b11?: begin w0 = /* x */  t5'($signed(e - 	b)); end 3'b100: begin casex (s3) 3'b1x?: begin w0 =  $unsigned(signed'(h) >>>  8); w0 >>= (g[13] >  s3 ? d[d[2:0] +: 1] /* x */ :	 k) +  w0 >  g; end 1: begin w0[30:29] >>>= f; w0 =
       b	<<<  (9'sh14c <<<  3) <  (w0 ===  f); end 3'bx10: begin w0 <<<= $unsigned($unsigned(g[13:8] ~^  e ===  e[7:7])); w0 =  g *  (e[5:0] &&  2'sh2) %  2; end default ; endcase end 3'b01?: begin begin if (g *   (w0[7] +  PU) <=  f -  ~ f /* x */ ? ((w0
      ? b :  c) !=  d) <<<  2 : // y + z
   4'(f +  d) % 
4) begin w0 =  ((a ? c :  d) >=   f +  w0  ? f[a +: 4] *  // y + z
  1'd1	: // y + z
   g[c] ||  e[6:6]) ? a
^  a :  $unsigned(k) >=  f ? (h[g[4:0]]
      &  e) ===  c
:
       s3; w0[d[1:0] +: 3] =  (5'd1
|  b ||  s3) +  ~^ (e[d[2:0] +: 2] /* x */ ? $unsigned(5'd29) :  b); end else begin w0 =  (b ===  {12'(d), d, w0}) >=  // y + z
  $unsigned(s3); w0[22:10] =  (f[9:8] inside {8, [5:87]} !=  d) >=  (w0 ^  w0[15:12] +  e); end end w0 =  (a * 3 <=  ~^ s3 >> 9) <<  8; end default: begin case (c) 4'd9: begin w0 = /* x */  g[12:4] ||  a ? d !=  'h15 :  e; w0[25:14] =  (g &&  s3) <<  5 ^  8'b111100 > 	b; end 0: begin w0[7:4] =  $unsigned(k); w0[7:3] += $signed(c[c[1:0]]  <<<  8 >>>  s3); end 4'd8: begin w0 =  f ||  (a ===  PI) -  (c
      ~^  h) >=  d; end default: begin w0[31] -= {4{d}}; w0 *= -((h[22:11]<  h[15:6])>>  8); end endcase end endcase end -3: begin begin if (byte'(g)) begin w0[30:30] =  s3; end end end default ; endcase begin begin w0 =  h +  // y + z
  ~^ (h[g[4:0]]	== 
k); end end end
  always @(posedge clk) q0 <= w0;
  always @(posedge clk) begin : b1 automatic logic signed [31:0] t1_0 = (h inside {7, [0:15]}) +  (a // y + z
  ~^  w0); automatic logic [31:0] t1_1 = e inside {5, [0:40]}; t1_1[d[1:0] +: 1] = // y + z
   | (e[5] <<<  5 <  (w0[28:28] ^  w0)) ? 0 /  ^ (b !=  b) :  ! w0; begin t1_1[31:31] |= g >  (k[32:30] >=  (t1_1 ^~  PS)) % 
      1; t1_1[13:9] &= (c[1:1] ? e <  (f inside {2, [3:11]}) :  s3) ? d :  k <=  /* x */ 9; t1_1[26] = g[10:6]; end q1 <= ^ (s3  <=  e ^~  f) ; end
  logic [47:0] r2 = 0;
  always @(posedge clk) begin r2 <=  ($unsigned(h[d[2:0] +: 1]) &  a >  (d
===  /* x */ e)) <  f; q2 <= r2 ^ d; end
  reg signed [6:0] w3; always @* begin w3 = a inside {5, [5:27]}; w3[6:6] =  h; w3 =  ^ g ^  (((k ? r2 : /* x */  k[d[2:0] +: 4]) |  9'd358) ^  d); end
  always @(posedge clk) q3 <= w3;
  always @(negedge clk) q4 <= b^  /* x */ ~ (w0 ===  w3 |   ^ b);
endmodule
