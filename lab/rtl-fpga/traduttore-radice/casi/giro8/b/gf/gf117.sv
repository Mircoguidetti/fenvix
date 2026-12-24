module gf117_c4 #(parameter N = 5, parameter signed [5:0] K = 3) (input clk, input [7:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y >>> 1;
endmodule
module gf117(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [32:0] q0, output reg [3:0] q1, output reg signed [12:0] q2, output reg [31:0] q3, output [23:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = + a ? b ~^  y[7:5] ^  (PI /* x */ ^~  // y + z
  x) :  x <<  0 ^~  1 +  /* x */ h; case (d[7:5]) -1: begin begin if ({PS, PS, k} |  $signed(x &  // y + z
  a)) begin t =  f[8] ? {b, g[d[3:0]]} ^  k :  g; end else begin t =	 $unsigned(a) ||  /* x */ 13; end end t =  (2'd3 -  d >>  2) -  f; end -2: begin begin if (h <  $signed(a)) begin t =  k[36:25]  +  b; end else begin begin if (^ f[d[2:0] +: 1] <=  (k >  3'sh1)) begin t ^= 5'd1 <<<  (a &&  x)
>= 
d; t =  ~& (y <  x | 
      y[6]); end end case ({a, b}) 6: begin t =  a /  3'sd2; t =  - x[3]; end 3'd5, 0: begin t =  $unsigned(h) >>>  0; t[15] <<= | h /* x */ /  5'd9; end default: begin t[c[1:0] +: 1] =  {PU, PU, 10'(32'd3894192040)}; end endcase end end end 3'd7: begin begin begin if (({f}<  PU)	-  (h ? 'h0 :  y[4:2])) begin t =  (^
      a ? 4 : | g[11:5]) <<<  k; t[14:13] &= $signed(t) ^  e[1]-  (h |  t); end end end end 3'd7: begin t <<<= f ? b %  8	: // y + z
   b ==  19; end endcase t -= $unsigned(c[3:3]); f0 = (d <= +k) <<  7; endfunction
  function automatic [9:0] f1(input signed [10:0] x, input [2:0] y); reg signed [15:0] t; t = (x ||  c[c[1:0]]) ^~  h <=  g |  // y + z
  1'd1 <=  f[12]; begin if (~| a) begin case (s3) 2: begin t =  $unsigned({3{PS}}); begin if ({f[3]} // y + z
  <<  (e[a +: 2] <<  33'd933236507)) begin t =  ((a ? k :  d) /* x */ ? 16'd62582 :  ~^	k) >>> 
7; t =  b; end else begin t >>>= {9'(b &&  /* x */ a), 5'(x), PU} >  ((16'sh99c1	? g	:
       e)	^  5'b11100); t -= f |  {12'(16'd13603), s3} <<  20'(c); end end end 4'd8, 0: begin t =  ^ c ~^  e +  (h[21:15] &  e); end 3'd2: begin t[c[1:0] +: 4] =  h[23] ~^  a ? 11 :  PN <<<  7; begin if (e >>> 
      0) begin t &= - k *  $signed('he5832ac >> 7); end end end -1: begin t =  h +  s3; t[10:8] -= h *  f[d[2:0] +: 2]; end default: begin t >>= {2{6'(t)}}  + 	$unsigned(0); end endcase end else begin case (e[1:0] + 1) 3: begin begin if ((~ h >=  h) %  16) begin t =  - (h ||  b); end else begin t =  (t >  t  ==  b) >>  /* x */ b; end end end 4: begin case (s3) -3: begin t[15:7] >>>= y[2:1]	^  x >=  g &&  (g <=  c) << 
      5; t =  1'sh1 ^~  (c[c[1:0]] ~^ PI)
      >>  b; end 3'd4: begin t =  {k[11]} <<<  b; end default: begin t =  {1{f}}; end endcase begin if (y >>  7) begin t[14:14] = /* x */  d[5:5] ? d :  {PU}; t[14:14] =  (+ 10 ? t5'(y)	:  a) ? (b /* x */ ||  16'she51d) -  f :  f >>>  9; end end end 1: begin t <<= k; end 2: begin t += (s3[1:1] >>>  1)*  t; end endcase end end t -= a >>  b *  y; f1 = '0 !=  $unsigned(a ? f :  16'd44708); endfunction
  wire signed [35:0] w0 = $unsigned(s3 >  a);
  assign q0 = byte'(g)
      -  (f[12:12] ===  k[14:7] -  a);
  reg signed [31:0] m1 [0:7]; always @(posedge clk) begin m1[d[2:0]] <= (b ? 4'd5 : /* x */  k[27:19]) ||  d === 
      d[6:6]; q1 <= m1[h[2:0]] * d; end
  always @(posedge clk) begin : b2 automatic logic [2:0] t2_0 = w0 ==  (a >>>  3 ? w0 /* x */ :  f[2:1]); automatic logic signed [0:0] t2_1 = a; begin if ('hc ? t2_1 &  2'd1 <=  a :  h[23]) begin begin if (~| c /  16) begin t2_0 =  'h3889d70b /  3'sd2	>  (g  <<  32'shfa43ab50 ||  '1 >  f); end end t2_0 <<= $unsigned(e  /  2) |  t2_0 &  c ~^ 	s3; end else begin t2_1 =  (b >=  e) >>> 
5 >  (t2_1
>>>   1 ^  g); t2_1 =  a ||  2 <=  ~^ w0; end end t2_0[1:1] |= k >=  s3[1:0]; begin t2_1 =  f; t2_1 =	 $unsigned(s3) !=  (b &&  t2_0) <  d; t2_1 -= w0; end t2_1 =  b -  '0  >  t2_1 ? f :  {7'(a)}; q2 <= d +  t2_0[2:0] <=  + d +  (t2_0	|| c) ; end
  logic signed [47:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else begin if (b
      -  4'b1 <=  // y + z
  a) begin r3[37:37] <=  3'd1 <=  w0[16]; r3 <=  s3[2:0] >>  b <<<  8; end end
  always @(posedge clk) q3 <= r3;
  wire [3:0] z4; wire [19:0] v4; assign q4 = {z4, v4};
  gf117_c4 #(8) u4 (clk, c  |  f ||  r3, {4'(k[13] ~^  k
      ~^  c[3:3])}, z4, v4);
endmodule
