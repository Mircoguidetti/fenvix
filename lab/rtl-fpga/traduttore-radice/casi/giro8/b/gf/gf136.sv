module gf136_c2 #(parameter N = 1, parameter signed [5:0] K = -14) (input clk, input signed [7:0] x, input [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y >>> 1;
endmodule
module gf136(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [63:0] q1, output [23:0] q2, output reg [3:0] q3, output reg signed [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [7:0] x, input [7:0] y); reg [8:0] t; t = d[4:0]; t += (b ^~  (x[5] ? g :  y)) &  (h ? x >  e[7:7] :  s3
      +  y); casex (e[1:0] + 1) 0: begin casex ({a, b}) 2'd0: begin begin if (k >  (~^ a /* x */ !=  8'd23)) begin t >>>= d[s3] >  (k >=  b); end else begin t >>= 'had0aab5 >> 
      5; end end end 2'b00: begin casez (s3) 3'b0??: begin t[8:4] =  (h /* x */ >>  6) -  4'(h); end -2: begin t =  byte'(y[s3]); end default: begin t =  h ===  h ? k[1]
^~  g ||  g	:  g; end endcase begin t =  e /* x */ ^  (t[8:1] >=  a)	%  3'sd2; end end 5: begin begin t *= c; end begin if ((y
      <  f ? h :  y) /  2) begin t[3] =  c; end else begin t[5] =  a &&  a; t += (t	&&  g[13:5]) *  (x // y + z
  >>>  9) >>>  (c[2:0] >>  0); end end end endcase case (d[7:5]) 4'd7, 2: begin t[5] =  ((32'shd8ba2c19	? t[7] :  y[s3])
? y[s3 +: 2] :  9'she2) <<  5; begin if (((t ? 4'she :  f)
      ^  b /  16) <  (g /* x */ ^ 	(t ~^  16'd47139))) begin t |= s3 >=  f !=  // y + z
  byte'(s3); end else begin t <<<= {g}; t[8:0] =  | (d
===  h) ||  13; end end end 3: begin t += $signed(a); end -2: begin casez ({a, b}) 2'd1: begin t *= d ~^  | (k ? g[7:0] :  c); t[5] *= t &&  f  +  y[c[2:0]] <<<  x; end 2'b?1: begin t -= (g ^  c) ===  ! x[6:6]; end 2'b?0: begin t =  c; t |= e; end 2'b0?: begin t =  ~& (f/  16); end default: begin t =  ((b||  t) ^  b) >  t; end endcase begin if (11 // y + z
  ? {k, d}  : g[10:8]) begin t =  k <=  a; t =  $signed(e)
      - 
(4'(f) &&  g[11:4]); end end end 4: begin begin if ((h[6] !=  (e ~^  3'sh6)) >>>  8) begin t |= (f[12:8] ? h[20:2] :  x) >>>  4; end else begin t =  | 8 ? a |  a :  (k[d[2:0] +: 3] ||  s3) <=  t[d[2:0] +: 3] +  d[2]; end end case (d[7:5])  3'd6: begin t <<= g; t =  d /  4'sd5; end 3'd3: begin t[d[1:0] +: 1] |= b; t = /* x */  ~^ (a ^  3'd7 <<<  4); end 3: begin t[8:8] =  ^ h	^  s3 // y + z
  <=  x; end 4'd14, 0: begin t -= (e !=  b) %  4'sd5; t =  k >>>  e; end endcase end endcase end 2: begin begin if (2'd1) begin casex ({a, b}) 2'b?0: begin t *= ~  e; end 5: begin t[3:1] ^= (h[25:21] ^ k) <  (9'shb8 ? b :  {b, PS, b}); end 6: begin t[c[1:0] +: 3] >>= (f[9] ^~  s3 ^  d) &  b===  !  32'd2846200316; t |= 20'(t); end default: begin t >>>= h[c +: 3]; end endcase end end begin begin if (x >>  9) begin t =  9'(~| (^ a)); end else begin t += (a ^   33'd683305210 ? b :  1'd1)  *  0; t ^= ~ (& g); end end begin if (a) begin t =  (b ^  16'd10772 ^  k <=  16'b11101011010111)
!=  g[d[2:0] +: 4]; end end end end 3: begin t =  a -  a; t >>= 18 -  c /  7 &&  | g; end default: begin begin t =  0; t &= h[29:26] +  ((8'sh6d ||  e[4]) <  c <<<  g); end casex (c[1:0]) 2'b??: begin t =
       3'b100 ||  k ? a >>>  0 <  x :  c[3:1]; end 2'b?x: begin t[4] = // y + z
   k; t -= {h[26:16]}; end 2'b0x: begin t[5:0] *= $signed(c); end 2'b0x: begin t -= 3'sh1; t =  2'd0 ^  (t ===   y) >>> 3; end default: begin begin if ((unsigned'(e) ? 3'sh6 :
 a) ? {k[16:2], PS} :  h) begin t[c[1:0] +: 4] ^= 9'sh17d <<<  9; t =  c %  // y + z
  8; end else begin t[1] =  f[s3 +: 3]; t[8:8] = (t <<  8  ? 'h5 :  1'd1) |  ~ 1'd1; end end t <<= +	g !=  d; end endcase end endcase if (y[d[7:5]]
+  ((k ? a:  a) &&  e <  5'd9)) return signed'(~& g); return t; endfunction
  function automatic [9:0] f1(input signed [7:0] x, input signed [2:0] y); reg signed [4:0] t; t = ~ (c ===  ! '1); t[2:0] |= f ==  k >>>  g; f1 = b === 
(2'd1~^  c); endfunction
  reg signed [3:0] m0 [0:7]; always @(posedge clk) begin m0[s3] <= {7'($signed(c))}; q0 <= m0[c[2:0]] ; end
  always @(posedge clk) begin : b1 automatic bit signed [9:0] t1_0 = k[d[2:0] +: 3] %  4; t1_0[6] =   &	a <<  3; t1_0[8:4] = + s3; case (c[1:0]) 2'd1: begin t1_0 =  e[3:1] *  t1_0 <=  ('1 ==  $unsigned('h3e455013)); end default: begin t1_0[4] =  {1{3'(h)}}; t1_0[3] =  (a ? h === f :  t1_0) *  f; end endcase q1 <= (b // y + z
  &&  c) <<  8 >>  (PU >  s3 <  16'sh2b3d) ; end
  wire [15:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf136_c2 #(17) u2 (.clk(clk), .x(^
      ((k <<<  6) /  4)), .y('he // y + z
  &  h ^  b ~^  /* x */ f &  s3[2:2]), .v(v2), .z(z2));
  reg [0:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 76; else begin if (c / 
4 ^~  (h ? {f, PS} :  k[c +: 2] >>>  s3)) begin r3 <=  (b| 	a) >  (e[a +: 2] &  c) |  b >>  2; begin r3 <=  f1(d[5:5], s3) !=  k |  c ^  (d[d[7:5]] ||  s3); end end else begin r3 <=  (s3 >> PS) *  (b ? g /  3'sd2 :  e[c[2:0]]	&&  s3); r3 <=  byte'(g) === 
      c >> 
      1 ^~  {11'(c), d, e}; end end
  always @(posedge clk) q3 <= r3;
  byte unsigned w4; always @* begin w4 = | (~ f) |  d; begin if ((w4 || 	3) >  $unsigned(r3) >=  (~d <  b >>>  s3)) begin w4 =  e? r3 :  33'd2807245592; end end end
  always @(posedge clk) q4 <= w4;
endmodule
