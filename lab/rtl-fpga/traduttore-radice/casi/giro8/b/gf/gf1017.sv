module gf1017(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg [7:0] q1, output reg signed [3:0] q2, output [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [3:0] x, input [7:0] y); reg [15:0] t; t = (h
||  a) +  b; casez (d[7:5]) 3'b???: begin t[15] =  $signed(8'd164 ? k[32:3] :  e) >=  ((h |  a) <=  g[5]); end 3'b111: begin t[c[1:0] +: 3] += $unsigned(t // y + z
  /  4) ~^  2'd3; end 3'b100: begin t =  c[c[1:0]]; end default ; endcase begin if ((~^ y[7:6] &  h >>>  e[d[7:5]]) // y + z
  ==  x) begin begin casex (c[1:0]) 2'b?x: begin t |= $signed(~^
x) == 	f; end 2'b1?: begin t =  $signed(b !=  t[c] >>  5); end 2'b0x: begin t >>>= (t[0] >  g[10:9] !=  a) /  16; t += s3 ^~  a; end 2'bx?: begin t[13:7] -= $signed(s3); end endcase t += d ~^  a; end end end case (c) -3: begin casex (d[7:5]) -1: begin t[14:5] >>>= g ? (d |  // y + z
  g) ==  g[9:0] <<<  c :  k; end 4: begin begin t >>>= x[1:1] >>  // y + z
  2; end t =  18; end 4'd10, 1: begin casez (c[1:0]) 2'b10: begin t ^= b &&  /* x */ (c? k[38:36] : /* x */  g) /  5; end 2'b?0: begin t =  e; t =  20'('h1); end 2'd3: begin t[8] =  f; end 3'd5, 1: begin t =	 c; t =  a <<<  8 !=  g; end default: begin t =  & {PU, 5'(y), g[d[3:0]]}; t =  d[7:1]; end endcase t >>= 'h3; end 4'd4, 1: begin begin if (y <  a^  c) begin t =  g  +  c ? 4'd1 &&  b :  2'd1; end else begin t <<<= {a}; end end begin if (f) begin t =  32'shd9eb4fb3 ? b :  {k, PS}; t[c[1:0] +: 1] >>>= (k <<<  2 ? e :  g) ? g ? t ^  g :  a :  s3[2:2] ^  k  ? a ~^  x[3:3] : /* x */  k; end else begin t[14] =  x >>  t; end end end endcase end 4'd3: begin casez ({a, b}) 0: begin begin if (~ e - 
(f ^~  20) ===  (12 <=  a) +  a) begin t =  ~& {a, d}; t =   g %  3'sd2; end else begin t =
       s3[2:2]; end end t[2] =  {a, PU}; end 2'b10: begin begin if (s3) begin t &= 4'(c >=  & y); t[c[1:0] +: 2] *= & (y ? f // y + z
  :  y) ===  x[3:1]; end else begin t[15:15] =  20 <<< 
      5; t =  (k[13:3] &  a) !=  (t ? k :  d[6:6]); end end end 2'b??: begin t[12:11] =  h	<  (h[g[4:0]] <  t) ? 3'sh0 :	 a; end 3'd6, 3: begin begin if (x) begin t -= g[14:2] ? y // y + z
  %  4 :  | c &&  s3 ^  c[0:0]; end else begin t =  d[s3]  ^  c <=  $signed(b); end end end default: begin t =
 b !=   e; end endcase t =  x ||   g; end 5'd11, 0: begin casex (s3) 3'b0x0: begin t =  9
%  4; end 3'b0x0: begin case (e[1:0] + 1) 0: begin t[2] =  t ^  d[s3 +: 1]	/ 
      4; t <<<= (f &  d <<<  b) // y + z
  !=  y[s3] /  4; end 2: begin t[13:13] =  c ~^  a; end 2: begin t =  4'(e); end default: begin t =  d <<  5; t[10] =  (a <<  2) *  (c +  h); end endcase t =  e *  (b ? ^ a // y + z
  :
 t ~^  b); end default: begin t |= a >>>  5; begin t =  g -  (b >>  PU)  !=  + 1'sh0; end end endcase end -2: begin case (e[1:0] + 1) 3: begin t[d[1:0] +: 1] =  g * 	~& x ^~ e; end default: begin begin if (1'd1
<<<  2) begin t[14:11] =  {PU}; end else begin t =  (4 // y + z
  ||  s3)
      <<  8; end end t *= unsigned'(t); end endcase end default: begin casex (c[1:0]) 2'b?1: begin case (e[1:0] + 1) 2: begin t[11:9] =  {e[6:2]}; t &= signed'(e[2]); end default: begin t &= (t5'(a) ? y :  c[3:2]) >=  ((g ||  s3[2:2]) >  d); t =  (e[5:0]
&&  t /* x */ ? PU===   s3 :  PN)
===  | 'h71d202da; end endcase t[10:8] ^= (h -  s3) *  g
? {d[0:0]} :  d <<  4; end default: begin case (e[1:0] + 1) 1: begin t[12:12] =  x; t[c[1:0] +: 4] =   13 // y + z
  ? t +  (s3 >  7) :  ~| {4'(h), PU}; end 4: begin t =  {a, k}; end 1: begin t =  s3 /* x */ >= 	(- a
>=  e); t =   ((a ? x :  PS) >=  c) -  (5
>  (s3 >=  b)); end default: begin t =  ! // y + z
  y[7:2] ||   ^ 33'sh1e863d753; end endcase end endcase end endcase if (~| unsigned'(! a)) return y // y + z
  /  16; return t; endfunction
  logic signed [15:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else r0[11:8] <=  4'd15 ===  $signed(k[17:1]);
  always @(posedge clk) q0 <= r0;
  always @(negedge clk) q1 <= r0 // y + z
  +   (d <<  1)	~^  s3[2];
  reg [3:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[s3][1:0] <= (f0(f[5:0], b) ||  g <  s3[2:0]) ^~  a; if (b) m2[s3][3:2] <= f0(~& (r0 /  8), b); end q2 <= m2[c[2:0]] * d; end
  wire signed [7:0] w3 = d;
  assign q3 = b &  (e /* x */ ? 4'b111 %  4 :  h);
endmodule
