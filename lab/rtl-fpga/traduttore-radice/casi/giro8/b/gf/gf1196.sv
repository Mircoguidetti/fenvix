module gf1196(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [32:0] q1, output reg [12:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [8:0] t; t = e; casez ({a, b}) 2'd2: begin t[8:8] =  unsigned'(h) <<  9; end 0: begin t += b; end 2'b1?: begin begin if (11) begin begin if (e >>>  2
      & 
t[d[2:0] +: 3]) begin t[7:7] =
       g ^~  y[4:4]; t[4] =  ! /* x */ $unsigned(f[6:4] ||  k); end else begin t -= ! (y |  e); t =  s3[2:2] >  16'sh8876 ^  c[c[1:0]] * 	s3[2] ? 15 /* x */ :	 |a; end end begin if ((g <=  (s3 ~^ s3))	<<<  9) begin t[7:5] ^= - (32'b11011001011000011101001000110101 >>  6); end else begin t <<<= t5'(t[c +: 1] <  h ? {12'(b), a, 11'(e[6])} :
 d // y + z
  >=  a); t[3:3] =
       a >=   ('0 ||  d[d[7:5]]); end end end else begin t =  16'b1010110100111011 ? | {PS, x}	:  int'(a); casez (c[1:0]) 2'b?0: begin t =  y /  16; end 2'b?0: begin t[6:4] =
       20; t[2] =  s3; end 3'd3, 2: begin t[d[1:0] +: 2] =  (PI ? s3 :  b) +  19 /  8 /* x */ *  c; t >>>= {PU}; end 2'b?1: begin t =  |
k; end endcase end end begin if ((y |  b) >>>  b) begin case (c[1:0]) 2: begin t[0] =  $signed(g[8:7]); end 2'd1: begin t[8:5] &= g[c] <=  ((11 !=  d) <  (d &&  b)); end default ; endcase end end end default ; endcase casex ({a, b}) 2'b0?: begin t[7] =  'h1cd132ab; end 2'd1: begin begin if (f[10:8] -  b ==  a ===  9'(b)) begin t[4:4] =  $signed({11'(y), PU, 4'(k)} % 2); t[1] ^= b; end else begin begin if (f) begin t *= {k, y}; end else begin t =  d *  (byte'(5'b11110) -  32'd1209359084); t =  a |  'h7; end end case (c[1:0]) 2'd1: begin t =  32'sh2b9fced8; t =  (f[2] // y + z
  ||  b ^~  5'd15) <<<   3; end -2: begin t =  ^ x; end default ; endcase end end begin casex ({a, b}) 2'b0x: begin t <<<= {PU, y} |  d[7:7] ||  x[6:1]; end 2'b10: begin t[8:8] =  g; t >>= {y, c[3:2], s3} ||  t[2:2]; end 2'b00: begin t[d[1:0] +: 2] =
       byte'(~^ d) *  ((b ? y :  y) /* x */ |  k
- 
g); t =  ^ b; end endcase t = /* x */  unsigned'(f); end end 2'b0?: begin casez (c[1:0]) 2'b1?: begin t =  {3{a}}; begin if (b ==  b ||  a) begin t[6:5] =  x ==  k; end else begin t &= b <=  (k[a +: 2] ===  9)  &  ~& h; t =  b %  7 ^~  11; end end end 2'b01: begin casex (d[7:5]) 3'bxx?: begin t =  unsigned'(32'd1590771887 <<  6); end 3'b0xx: begin t >>>= e[2:1] <=  k; t[4:3] =  ~ ({b} >>  b); end default: begin t[c[1:0] +: 3] -= (y |  8 &  t[5:2]) ^ 	g
      / 
      16 &  15 %  1; t = // y + z
   g; end endcase t =  h[25]  +  + (f <<<  3); end default ; endcase end 2'b?x: begin t =
       y[d[7:5]] ? c[3:2] %  16 :  '1 /* x */ >>>  4; begin if (~| b &  k) begin case ({a, b}) 5: begin t[2] <<<= c /* x */ !=  k; t[5:4] =  !(k === 
& e[3:3]); end -2: begin t =  13	<<  (s3 ? 4'(y) :  x); t =  a; end 3'd7, 1: begin t[8] = s3; end endcase t[7:4] &= x  << k <  h &  s3; end else begin begin if (h >=  (x[10:9] !=  e) |  (k ? a :  b) * 
(a -  k)) begin t =  s3 >>> 
(h <  33'd4626963566 <   8'd250); end else begin t =  y ^  e; t[0] *= 32'd2595908238; end end end end end endcase t <<<= e // y + z
  >>  1; if ((d[6:3] !=  x) >  f <  ~& (4
&&  b)) return t >> 	0 !=  (g[c +: 3] ==  c) -  ! 3'd5; return t; endfunction
  reg signed [15:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[c[2:0]][7:0] <= | (f <  e[s3 +: 1] !=  $unsigned(a)); if (b) m0[c[2:0]][15:8] <= e[4:3] /  7 -  (c[3:2] -   d[4]); end q0 <= m0[c[2:0]] + e; end
  int unsigned r1;
  always @(posedge clk) begin r1 <=  b; q1 <= r1 + 1; end
  logic [0:0] r2;
  always @(posedge clk) begin begin r2 <=  c[c[1:0]] >>  8 ? f &  {PS, s3[2:0], 11'(f[s3 +: 4])} :  $signed(- b); case (e[1:0] + 1) 3: begin begin r2 <=  r1 <<<  6~^  // y + z
  {PS, d}; r2 <=  r1 // y + z
  ==  $unsigned($signed(b)); end end 2: begin r2 <= e[4:4]; r2 <=
       ~
      a; end 3: begin r2 <=  f; begin if ((1'd1 ^  a >>  6) >= 	({d, s3} ~^  // y + z
  e >>> 9)) begin r2 <=  {k, PU} &  h[21:9]; r2 <=  h <<<  5
      ||  19; end else begin r2 <=
       $signed(PU /* x */ >=  c) <=  (e |  k); end end end 1: begin casex (c) 5'd19, 2: begin r2 <=	 ({d, PU, b} ? s3 :  8'd234) <= 
k; r2 <= // y + z
   c ~^ 
      f; end default ; endcase end endcase begin if ($unsigned(k /  8 >>>  5)) begin r2 <=  {1'(h[31:31]), 8'(r1[19:9] %  1)} >>>  (h ? a : // y + z
   a)
%  4'sd5; begin if (1'b1 <<<  // y + z
  7) begin r2 <=  (r1 &&  f <=  g) - 
      h; end else begin r2 <=  ! ({2{PU}}
+   + g); end end end end end q2 <= r2 ; end
  logic signed [3:0] r3 = 0;
  always @(posedge clk) begin r3[3:2] <=  PN; q3 <= r3 + 1; end
endmodule
