module gf1048(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [63:0] q1, output reg [3:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [7:0] x, input signed [7:0] y); reg [15:0] t; t = (a ^ 	9'b11111001 != 	d) <<  5; t >>>= e |  k &&  // y + z
  ~^ x; begin t[15:15] ^= e[c[2:0]] // y + z
  |  f[c +: 1] >>  9 ? ^ x <<< 
      (1'd1 ? 3 :	 b) : // y + z
   e[s3] ^~  h[2] ? b :  y; end case (c) -2: begin t[7:6] =  (6 ^~  f) +  PI	<=  (c ||  k <=  k); t =  PS; end 5'd23, 3: begin case (e[1:0] + 1) 3: begin t ^= ((c ? x :  s3) ? c :  b
      <=  // y + z
  b) / 	4'sd5; casex (s3) 3'bxxx: begin t[13:2] =  h[29:21] ===  d; t =  (f ^~   8) -  d; end 4'd2, 3: begin t = // y + z
   $signed(x) ? e :  $signed(a) <=  (y &&  c[1:0]); t <<<= ^ byte'(y); end 3'b??x: begin t =  c	? $unsigned(1) :  e; t <<<= (d /* x */ ||  a) >>>  8 ? y>  g :  b *   $unsigned(g); end default: begin t =  (x[7:7] !=  a ^~   b) <<<  0; t *= $unsigned(33'd6852896412 >= d); end endcase end 2: begin t[15] &= $unsigned(t ? 8'd16 // y + z
  :  x)	<<<  '0; end default: begin begin if (int'(s3 >=  b +  16)) begin t *= h -  5 >>  2; end else begin t =  $signed(y[5:2]) /  16; end end t[13:11] *= ^ (~^ // y + z
  k[c +: 3] &  t); end endcase end default ; endcase f0 = 8'b10110 / 16 ? $signed(& a)
:  t[d[3:0]] &  x; endfunction
  function automatic signed [7:0] f1(input signed [10:0] x, input signed [2:0] y); reg [8:0] t; t = k; casex (c[1:0]) 2'b1x: begin t =  $unsigned(1'sh0); end 2'b11: begin t =  (0 || 	! 33'b11110010110100111101010011000111) !=  b; casez (e[1:0] + 1) 4: begin casez (d[7:5]) 0: begin t[c[1:0] +: 1] =  e[0] >>  1; end 3'b110: begin t =  (k ||  e <<  4) <<<  $signed(a); t =  b <  (g[s3 +: 4] ? PS	===  3'b111 :  $unsigned(t)); end 3'b11?: begin t >>= t; t[c[1:0] +: 3] =  15; end 3'b11?: begin t[1:0] =  ~| y[2:2]; end default: begin t[5:5] =  & e >>>  (x
>>>  1) ^  y; t =  ~^ (| (s3>>> 
      '1)); end endcase begin if ({1{s3}}) begin t[d[1:0] +: 3] |= x[0:0]; t[1] =  32'she956792d; end else begin t[2:0] =  ~ {3{f}}; end end end 2: begin case (c) 0: begin t =   {7'(d), d, h[30:26]}; t[7:6] >>>= ~ (~^ a); end default: begin t =  b; end endcase t =	 e ^  e[c +: 3] %  4 ? - c[2:1] :  d ===  2'b1 < 
b; end 3: begin begin t <<<= 1'd1; t |= f *  (y << 
      9) ^  h >>  5 >  e; end end 1: begin begin if ($unsigned(c -  e[7:6])) begin t[8:5] =
       12; end else begin t ^= e[6:3]  <<  ^ t; end end case (c[1:0]) 5: begin t[3] =  t; t =  {x, PU}; end 2'd3: begin t =  t ~^  d ~^ f <<  2 ^~  y; end default: begin t[c[1:0] +: 1] += f[d[2:0] +: 3] ? y ? b :  a :  ~ h; end endcase end endcase end -1: begin begin if (3) begin t -= h; end else begin t =  s3[2:2] ? $unsigned(g) :  (k >>>  3)/  2; case (c) default: begin t =
 PU
>=  ~^ h; t =
 h; end -2: begin t =  s3; end 4'd8: begin t =  ~ (s3 /  4); end endcase end end end default: begin t[7:7] = t; t =  b ^~  t ? s3 :  e *  d ? k[35:24] <  g[10:10] :  h; end endcase t >>>= {c, d, s3}; f1 = b *  f -  (32'd3302208131 *  k ^  (f ? '1 /* x */ :  3'sh0)); endfunction
  reg signed [3:0] m0 [0:7]; always @(posedge clk) begin m0[s3][1:0] <= $signed(d); q0 <= m0[h[2:0]] * d; end
  reg [3:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[s3][1:0] <= (a  ^~  // y + z
  4'b10 ? s3 : // y + z
   d <<<  0) <=  & {PU}; if (b) m1[s3][3:2] <= s3; end q1 <= m1[s3] ; end
  reg signed [69:0] r2;
  always @(posedge clk) begin r2 <=  $signed(e) -  5'sh10; q2 <= r2 ; end
  always @(negedge clk) q3 <= f1(5'sh1e, 5);
endmodule
