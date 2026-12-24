module gf1190_c2 #(parameter N = 1, parameter signed [5:0] K = 17) (input clk, input [3:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = K + y;
endmodule
module gf1190(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [31:0] q1, output [15:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input [2:0] y); reg [4:0] t; t = (3'sh5 ^~  f <=  a) *   (b >  h); begin if (c[c[1:0]] >>  7 ==  (h ^  $signed(g))) begin begin if (1'b1) begin case (d[7:5]) default ; 2: begin t[4:4] =  {b}; t &= y[0:0] %  5; end 4'd14, 3: begin t =  d; end 3'd3: begin t[3] =  13 ||  $signed(x -  c[2]); t =  |  h[30:30]; end endcase end else begin begin if ((e &&   b *  5'sh11) ^  a) begin t[1] =  c; end else begin t =
       - c[1]; t += $signed((a /* x */ >>>  c) -  ! e[s3 +: 2]); end end t[4:4] >>= 13 |  t >>  2; end end casez (c) 5'd24, 0: begin t =
       c[2:1]; t =  g[s3 +: 2] >  & b; end 4'b0?00: begin casex (e[1:0] + 1) 3: begin t[0:0] =  'h406c0d73
>>>  /* x */ - h; t >>= $unsigned(19  ? s3 :  s3); end 4: begin t =  2 /* x */ >>  4; t =   k <<<  7; end 2: begin t[3] =  signed'(!
      (e <<  5)); t =   x |  f; end 4: begin t >>>= ! (y  -  'h2a5faf0); t >>= c; end default: begin t[2] =  y; end endcase end 4'b11?1: begin t[3:1] =  unsigned'(b) -  ((t[4]
      ? d :  e[4:4]) >=  a >>  4); end default: begin casex (s3) 3'bxx1: begin t =
       d ~^  ~& (h
|  g); t =  {PU} ^ 
16; end default: begin t =  t; t[1] =	 ~| (k ^  d) ? a :  ! '1 ||  x >=  f; end endcase casex (e[1:0] + 1) 1: begin t = /* x */  y <<<  9; end 4: begin t[1:0] =  (y
&  5)  /  4; t =  (9'd132 |  6) >  c[1:1] ? g[10:8]  ==  c +  19 :  int'(h ? g :  e); end 0: begin t += f ===  b -  b ? g / 
5'd9
      >>>  6 :  9'd443; end default: begin t =  s3 ===  (b &  16'b1000000001011000) ^  (e[6:3] ^~  b) ==  s3; t[3] =  (f >=  // y + z
  s3 &&  (y ? b : s3)) >>  8; end endcase end endcase end else begin begin if (16'sh2ea9 ===  g <<<  x[7:4] ? ~ (s3[1] ==  g) :   t ===  (e[6:5] ? g :  b)) begin case (c[1:0]) default: begin t <<= y[1:1] >  $signed(y[2:2]) ? PS >=  33'd6681930965
:
       ~& x; end 3: begin t[4:3] =  8 ? c :  {f, d}; t =  y; end 2'd1: begin t[3:3] <<= y[0] ~^ 
      e[3:1]; end 3: begin t[2:1] =  ('1 ^~  k) ==  $unsigned(d[7:0]) ? k[d[2:0] +: 3] ||  e :  f; t =  {PS}  -  ((s3 >=  f[a +: 2]) <<<  3); end endcase end else begin begin t[4:0] =  ~^ (s3 >  'h5); t =  ^ (y ^~  (s3 &&  33'b101011010010101001111110000110001)); t -= s3; end end end end end t[2:0] =  (e ? y :  c)	*  ($unsigned(t) ~^  (y ^  d)); case (e[1:0] + 1) 0: begin begin if (PI) begin t[4:4] =  & (& h[15:11] >>  3); t >>= + (3'sh2 ? a /  5'd9 :  k &&  a); end else begin t[4:4] =  a; end end begin if ((5'sh16 ? c  ~^  t[0] :  s3[1:0]) -  (x[6:5]
>=  e[5:5])) begin t =  9'(y <<  0  ==  4); begin if (15) begin t |= $signed($signed(k) // y + z
  ? f :  & b); end else begin t[2:0] =  h; t <<<= $unsigned(2'sh2) ^  '0 /* x */ ===  14; end end end else begin case (c[1:0]) 2'd3: begin t =  $unsigned('h4); end default: begin t[1] <<<= signed'(f /* x */ + 5'sh5 ? a + 
      h :  b); t =  g[d[3:0]]	^~   k // y + z
  -  32'b10100100101000011111001001000011 ? t : // y + z
   d[6]; end endcase casex (d[7:5]) 3'b??0: begin t =  {PU}; end 3'b10x: begin t =
       {e[s3 +: 1], k[20:19], e}; t[3:3] =
 $unsigned(| b); end 4'd3, 0: begin t[1:1] =  h; t[4:4] =  & t ^ 
y; end default: begin t =  e; t |= - b <=  {y, t}; end endcase end end end 1: begin case (d[7:5]) -1: begin begin if ($signed(t[4:2]) <<  6) begin t = // y + z
   s3 >>>  7 ? t[3:3] :  f[12:10]; end end casex (e[1:0] + 1) 2: begin t >>>= (3'd2 |  c) *  (b <<  6); end 4: begin t[4:2] =  s3; t[4:2] =  a // y + z
  ==  c[3:3] / 
4'sd5; end 2: begin t[0] =  b
>>  7 &  g; end default: begin t[3] =  k[34:22] %  7; end endcase end 4'd11, 2: begin case (c[1:0]) -2: begin t =  ~& (x[6] <<<  4); t[4:4] =  c; end 3'd7, 1: begin t <<<= (x <<  8 ==  ~^ x) /  4; end default: begin t += a <<<  6; t[3:3] =  2; end endcase end default: begin begin if (s3 || 	y) begin t <<<= $unsigned(s3 *  s3 >=  (b ===  g)); t =  f ||  (e ~^  y) >>>  g	- h; end end t *= | /* x */ y; end endcase t >>>= b ^~  y
      ? {5'(d? e :  x), c[c[1:0]]} :  a ? g :	 y // y + z
  ? b : // y + z
   b; end 4: begin begin begin if (a >>>  (b ^  (c ^~  3'd5))) begin t =  'h25; end end t =  h -  y[2:0]; end end default ; endcase f0 = & k[s3 +: 1]; endfunction
  always @(negedge clk) q0 <= f;
  reg [15:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1 <=  !  c ^~  s3[2:2] ^  $signed(e[d[7:5]]);
  always @(posedge clk) q1 <= r1;
  wire [7:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1190_c2 #(3) u2 (.clk(clk), .x(d <  (c	? s3 :
       d /* x */ *   8'd140)), .y(c >>  8 ~^  e), .v(v2), .z(z2));
  always @(posedge clk) begin : b3 automatic logic signed [47:0] t3_0 = ~^  a ? {a} ||  a :  byte'(k ||  3'sh2); t3_0 =  {r1, b} <  ((h[d[4:0]] ||  a) <=  (9 |  a)); t3_0 <<<= a; case (d[7:5]) 3'd6: begin casex (c) 4'bx0??: begin casez (c[1:0])  3: begin t3_0 <<<= $unsigned({f}); t3_0[17:1] =  s3; end 2'b1?: begin t3_0 <<= a; end 2'b?1: begin t3_0 = // y + z
   {a, c, PU}; end 2'b??: begin t3_0 =  signed'(d ^~  PS) >= t3_0; end endcase end endcase case (e[1:0] + 1) default: begin t3_0 <<<= 9; begin t3_0 =  9'shf7; t3_0 -= | s3; end end 1: begin t3_0 =  t3_0; t3_0[42:21] =  a >  $unsigned(^ f); end endcase end default: begin t3_0 =  (16'b1100110011100 ? t3_0[s3 +: 1] :  k	===  h[8]) >=  e; casez (d[7:5]) 3'b?00: begin casex (d[7:5]) 3'b?00: begin t3_0 >>= & h; t3_0 =  f0(r1[6] *  c, t3_0 ^~  t3_0) ? t3_0 +  (19 ? f :  b) :  d ===  a; end default ; endcase begin if (b >>  2 >>  2) begin t3_0 =  {a} <  g; end else begin t3_0[d[1:0] +: 3] =
       d; t3_0 =  ^ f[12:11] * 
      (f ~^  16'sh3f8a); end end end 3'b111: begin begin t3_0 ^= d !=  g
      *  c ? g :  k; end end 3'b??0: begin t3_0 >>= k[s3 +: 3]; t3_0[40:31] >>>= b; end 3'b??1: begin begin if (| s3 <<<  (s3 |  t3_0[a +: 2] ? e[6:2] :
 a)) begin t3_0[38:26] =
 t3_0 ? (g ? a :  e) // y + z
  / 
      8 :  3 ~^  (f ? h :	 s3); t3_0 *= h
<<<  5; end else begin t3_0 =  a <<<  'h3; t3_0[47:47] =  ~^ ((f ? k :  b) >>  PI); end end t3_0[34:26] =	 f0(h[31:25], 32'd4026668699 == 	f[6]) // y + z
  -  d; end default: begin begin t3_0 |= k &&   ~& (b >>  8); end end endcase end endcase q3 <= (e ? f ? s3 :  d :  r1) ^  1'b1 ; end
endmodule
