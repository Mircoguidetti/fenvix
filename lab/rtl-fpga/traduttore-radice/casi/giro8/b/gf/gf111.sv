module gf111_c1 #(parameter N = 4, parameter signed [5:0] K = -2) (input clk, input [32:0] x, input [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = x % 5;
endmodule
module gf111_c2 #(parameter N = 4, parameter signed [5:0] K = 0) (input clk, input signed [7:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = x % 5;
endmodule
module gf111(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output [27:0] q1, output [35:0] q2, output reg [3:0] q3, output reg [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input [7:0] y); reg [15:0] t; t = ~ /* x */ d <<<  1; casex ({a, b}) 3'd5, 1: begin t <<<= (g ==  h[27:14] ? t :  g[3:0]
^  f[0]) <=  y[6:2]; casez (c) 4'd7: begin begin if ($signed(a ? h :  t)) begin t[9] =  f ? & y[c[2:0]] :  h; t >>>= | // y + z
  s3; end else begin t[8] =  (s3 <=  e[d[2:0] +: 4]) +  & (c >>  5); end end begin t =   $unsigned(5 +  h ~^  e); t[10] =  ~^ {4{t}}; end end 4'b000?: begin begin t =  g -  c <=  9 !=   k; t -= s3[2:2]; t[d[1:0] +: 2] &= c /  5 ~^  e >>>  3; end case (e[1:0] + 1) default: begin t[1] =  1'sh0 <=  b; t =  (h ? g :
       e) /  4'sd5; end 2: begin t =  {2{x}} &&  d; t[15] =  ~^ // y + z
  (s3[2:1] %  1 &&  {k, 11'(g), t[c +: 2]}); end 0: begin t <<<= 16'd21298 <<<  3; end 3: begin t =  {PU, PS, g} <<<  4; end endcase end 4'b1?10: begin t[10:9] += {4'(PU), PU, 11'(k)} >>>  // y + z
  (a  <=  g); begin t =  {PS, g}; t[13:2] =  d[3] >=  (b ^  s3 ? h ~^ 'h4b :  16'b11001010001100); t =  b &  & s3; end end endcase end 2'b1?: begin begin t[c[1:0] +: 1] =  unsigned'(y); t =  {b}; t =  c; end end 3'd7, 1: begin begin if (~| b) begin t[6] = // y + z
   signed'(b) >>  4; t >>>= 33'b111110100111110011101100000100001 ? | (h[c +: 4] >  g) :  f[9:8]; end else begin t *= b <<<  y; end end begin if (t ===  17 >>  7) begin t[9:7] ^= d ? g ? 16'd959 :
 s3[2] :  t[15:15] >>>  e <<  8; t[5] |= {6'(g), g, c[2:2]} ==  {4{d[4:4]}} &  ((9'd433 ? y :  d) ? + a :  s3); end end end default: begin t =  (b |  // y + z
  t) >>  3 ? e[s3 +: 2] :
       d[s3 +: 1]; t >>>= (c <<  7) +  ~ (& // y + z
  e[4]); end endcase t =  + (g[12:10]
<  s3) != {e, g}; begin if (k) begin t[15:12] <<= {c} !=  PS <=  k[d[2:0] +: 4] <=  g; end else begin casez ({a, b}) 2'b11: begin begin if (c |  & g) begin t =  a /  8; end else begin t =  ~| 'h2824005d; end end begin t =  k; end end 2'd0: begin t =  e[c[2:0]] << 5 ? f :  (c >  y) -  f; t[8:2] >>>= (c ? ~& b :  'h5) ~^  {k, e, x[7:2]}; end 2'b??: begin begin if (h[15:2]) begin t =  h >=  d[6:4] // y + z
  ==  ($signed(f[9:7]) // y + z
  ^  d); t =  + (g[15:15] ^  {f[a +: 3]}); end else begin t =  c[1:1]; end end t =	 $unsigned(1'sh1 ? c :  'h8) ^~  ~&
      (PS ^  c); end default ; endcase end end if (c[3:0]) return {d, c, PU} /* x */ %  5'd9; return t; endfunction
  function automatic [7:0] f1(input signed [3:0] x, input [2:0] y); reg [15:0] t; t = t &  (1'sh1 ^~  b); case ({a, b}) 1: begin t[12:7] = /* x */  y[2:2] >>   4 ||  ~^ {e, h}; begin if (! s3) begin begin if (b) begin t =  g; t[14] <<<= ~| ((32'shf85b2854 &  x) %  1); end else begin t =  ! (^ a &  signed'(d[4:2])); t =  y; end end end else begin t += ((k ? x
:  a)  && 
      33'sh2449b826 /  2)==  y; end end end -1: begin t =
 t[15:14]; end 3'd6, 1: begin t =  $signed(h); case (c[1:0]) 1: begin begin if ({d, 7'(c ===  a), g}) begin t =  $signed(PU <  x[1:0]) *  // y + z
  e; end end t[9:9] =  a; end 3: begin case ({a, b}) 3'd5, 3: begin t[15:6] += c; t = $unsigned(t[13])	%  1; end -2: begin t >>= f &  c; t <<= | f *  y; end -3: begin t += ~|
d; t =  ~^ (c[2:2]
      <<<  3)
      %  4'sd5; end endcase begin t[12] &= PU; t[9:4] &= | h ? $unsigned(s3[0]) ? h[d[4:0]]  %  8 :  d :  {PU}; t =  PN <<<  f[4]; end end -1: begin begin if (k ? -
(a
^  g) :  t[14:14]) begin t[c[1:0] +: 1] ^= g !=  f; t[2] =  {g, s3[0:0]}; end else begin t[15] |= ~^ (! 'h2); t =
 $signed(x) |  k[28:21]; end end end default: begin t[13] =  - h; end endcase end default ; endcase t[d[1:0] +: 2] =  c -  y ? (k &&  s3) <<<  6 :  e[5:2]; case ({a, b}) -1: begin begin if (~| (c
~^  ~ y)) begin t[d[1:0] +: 4] -= {g[7:2]} <  k[29]; t[13:0] =  ((1 >= a) >>>  3) %  8; end else begin begin if ((a !=  /* x */ x &  {PS, c, c}) ==  f
<=  (d ==  t)) begin t =  e[d[7:5]] ? y :
       g; end end end end end 2'd2: begin t *= 9 >>>  0; t >>>= k &  5'd24 &&  9'shfa +  k[38:38]; end -3: begin t[9:0] *= 32'd2582720521; t =  f &&  + k; end 7: begin begin if (('1 !=  (b ? f :  k)) /  // y + z
  16) begin begin t -= 33'sh152827827 %  3 ? 33'd639035721 :  y; end end end begin if ($unsigned(x |  e) /  1) begin t[1] =  {e, x}  <<<  8 /* x */ ===  y; t =  9'(d
      ^~  PU) %  5; end end end endcase f1 = $signed(h[22]); endfunction
  logic [2:0] r0;
  always @(posedge clk) begin begin r0 <=  d[s3]  >=  /* x */ k; r0[1] <=  a; begin if (b *  {h, k, PU}) begin r0 <=	 '0 >  d; r0[1] <=  9'd485%  3'sd2 -  (f ^~  s3	&&  (s3 ? c :  a)); end end end q0 <= r0 ; end
  wire [7:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf111_c1 #(.K(5'shb)) u1 (.clk(clk), .x(s3 <=  k ? e <<<  4 :  4'd12), .y(33'sha4d35ede // y + z
  /  5 ~^  d), .v(v1), .z(z1));
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf111_c2 #(26) u2 (clk, ~& ({PS} <<<  6), k >= 
      k <  r0 / 
      8 > 	r0, z2, v2);
  always @(negedge clk) q3 <= (b &  ~ f) >  (unsigned'(8'sh68) ||  e[7:0] >>>  // y + z
  8);
  always @(posedge clk) begin : b4 automatic logic [47:0] t4_0 = a <  /* x */ (d ==  a ? e[7:3] :  c[3:0]); automatic byte t4_1 = ({h, h}
? s3 :  h ? f[6:2] :  k)
|  s3; begin if (f0(a
      /  3'sd2, h) <<  8) begin begin if (s3[0:0]) begin t4_1 =  (4 +  c) %  4 /  16; end else begin t4_0[22:4] =  e == e ? 2 ? c[3] :  g[10:7] :  a; end end end else begin t4_1 =  $unsigned(^ r0); end end t4_0[38:28] =  t4_1? e[s3] -  a < 
      e :  r0; begin if (f <=  f) begin t4_1[d[1:0] +: 4] =  $unsigned(c) != f0(t4_0[1] <<  t4_0, - t4_1); begin t4_0 *= g; end end else begin case (c[1:0]) 6: begin t4_1 =  PI  *  {t4_1, a}; begin t4_0 =  | t4_1[c +: 3] +  ((e |  f) !=  a); t4_1[6] >>>= ~| d ? g[d[3:0]] :  ~ /* x */ b; end end endcase end end begin if (r0[2:2]) begin begin if (~& (h <<<  6 >>  /* x */ b)) begin begin if (t4_0[39:29]) begin t4_0 &= t4_0[1]; t4_1[6] =  32'sheb18a091 <<  a; end end end else begin t4_0 =  ! (g >  13); begin if ($unsigned(| h >  h)) begin t4_0[29] =  13; t4_0 =  ! (r0 -  (b !=  e)); end else begin t4_1[4:3] |= - (r0 ^  f[a +: 4]) ? $unsigned(f ^~  13) // y + z
  :  c
<<  4; end end end end end end q4 <= 6 <  & r0 ; end
endmodule
