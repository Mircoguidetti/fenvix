module gf107_c4 #(parameter N = 5, parameter signed [5:0] K = -1) (input clk, input signed [32:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y - x;
endmodule
module gf107(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg signed [63:0] q1, output reg [3:0] q2, output reg signed [31:0] q3, output [23:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [3:0] x, input signed [7:0] y); reg [15:0] t; t = b <<<  5	<  (d  ===  9 ==  h <  'h25816a1b); begin case (s3) -3: begin begin t = /* x */  ($signed(y[s3 +: 2]) ||  g) >  (y ^~   g); t |= 1'b0; t =  $signed(k[35:7]) >=  (g |  a ? f :  '0); end begin if (PN? d ? t[d[3:0]] :
 s3  :  h ===  (f[5:2]	? x :  x)) begin t[c[1:0] +: 3] <<= ~& // y + z
  (y ~^  k ^~  b); end end end 4'd3, 0: begin casez ({a, b}) 3'd2, 3: begin t -= (y[7:4] >=  d) << 
      0 ^  y[s3] -  'h76cb7db7; t =  k |  (x |  16'b10001010001011) ||  ~^ 33'sh1c507a261; end -2: begin t[c[1:0] +: 4] =  k[30:22] *  e ? 9'sh1c0 <  | y :   a; end default ; endcase t = // y + z
   | 8'b11110000; end 1: begin begin t =  unsigned'(y[2:1]); end end default: begin begin if ({f, PS, f}) begin t[11:11] += x[3:3] >>>  d[1]; end end t[14] =  a; end endcase end t[13] &= x[3:3]; t[14:12] =  | (b /* x */ ==  b); f0 = - (!
      g) ==  g; endfunction
  function automatic [9:0] f1(input signed [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = x >  b; t[11] =
 f[12:8]; if (e ? f :  b) return 33'sh1151dd194; return t; endfunction
  shortint r0 = 1;
  always @(posedge clk) begin casez (d[7:5]) default: begin r0 <=  a <<<  9; end 3'b?11: begin r0[14:12] <=
 g |  e; end 3'b?00: begin begin if ({3{PU}} >  $signed(g) <<  5) begin r0 <=   5; begin if (16 &  /* x */ s3) begin r0[9] <=  d[s3 +: 2]; r0 <=  e; end else begin r0 <=  ~
      (d	<  e[c +: 3]) ? k[c +: 2] ? 'h50584a77 ^ a :  f ? b  :  s3
: // y + z
   g[c] -  a; end end end end case (c[1:0]) 5: begin r0[4:0] <=  ({b, PU} ? d :  g) ===  e; end 2'd0: begin begin if (g ==  a) begin r0[7:6] <=  h[16] * 
      a; end end begin r0[14:12] <=  9'(h[4:2] *  (2'sh0 +  f)); r0[15:0] <=  c[c[1:0]] ===  b ? (32'd1649073343 ? d[1:1] : 'h4bbb3704) *  a :  f; r0[14:11] <=  ^ c[c[1:0]]; end end 6: begin begin r0[15:14] <=  $signed(t5'(PN >=  s3)); end end 2: begin casex (c) 5'd30, 2: begin r0 <=  s3; end -2: begin r0 <=  f1(s3, h[g[4:0]])|  c[3:3] ==  (b ? 1'sh0 :  33'd736434528); end 4'b1x10: begin r0 <=  g[14:10]<  d; r0 <=  b; end 4'b??0x: begin r0[9:6] <=
       h ===  h
      ~^  + s3; r0 <=  e ? $signed(c) :  f1(a, g[s3 +: 1] ? k :  32'shd06bbe6a); end default: begin r0 <=  20; r0 <=  d <  'h3 &&  c ? h[d[4:0]] // y + z
  +  (a <  c) :  $signed(g); end endcase r0 <=  k; end default: begin r0[1] <=  - (^ e >  d[4:3]); begin if (f +  (h ===  20'(f[11:11]))) begin r0 <=  h; r0[10:8] <=  f; end else begin r0 <=  20'(k // y + z
  <=  10); r0[6] <=   &	(b ==  f)	== 
      (g ^  byte'(b)); end end end endcase end 3'b??1: begin r0 <=  14 ? (d[c[2:0]]	<  1'b1) >>  4 :  c; case ({a, b}) 0: begin casex ({a, b}) 2'bx0: begin r0[9:4] <=  s3; r0 <=  b  ==  a -  (d
-  d); end 2'bx0: begin r0[12] <=  (5 % 5 ? 32'd340515001 ^  a :  5'd13) +  2'sh2 %  5; end 2'b0?: begin r0[13:12] <=  f[4:0] === 	d[s3] // y + z
  ? $unsigned(c) : /* x */  (d |  e) +  9'd379; r0 <=  $unsigned(g) ? f0(g, 6) >  b  :  h[a +: 1]; end default: begin r0 <=  s3[2] - $unsigned(s3 -  h); r0[15:6] <=  {e[4:0], b, k}; end endcase end -1: begin begin if (8 <<<  t5'(g)) begin r0 <=  (a >  h) >>>   (h <<<  2); r0 <=
 33'd3146500620	*  f ^~  a *  // y + z
  c[c[1:0]] -  ^ h; end else begin r0 <=   (k !=  c ? k[34:28]	:  a <  a) /  1; end end end 2'd3: begin r0 <=  $unsigned(f[5]) ==  $unsigned(s3); end default: begin r0[14:9] <=  d[3:0]; end endcase end 3'b011: begin begin if (h >>>  0) begin begin r0[3] <=  k %  3; r0 <=  a ? b	>>  h :  ('0 ==  b) >=  b; r0 <=  g ? c:	 20 %  4'sd5; end casex (d[7:5]) 3'b?x0: begin r0 <=  !a; end 3'b?x?: begin r0 <=  ~^ (e[3:3] + 
      f &  (k &&  h[d[4:0]])); r0[c[1:0] +: 1] <=  f1(b, ~| c); end default: begin r0 <=  f ? $signed(f[c +: 2]<  b) :  ^ 8'd54 %  4; end endcase end else begin r0[13:13] <= /* x */  b ? {PS, e} : /* x */  ! b >  (c /* x */ !=  e); r0[14:7] <=  (b >>  6) +  h; end end end endcase q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic [3:0] t1_0 = (k[36:16] ? s3 :  h) >>>  1 <=  & (a ~^  k); t1_0[3:2] =	 4'(a)
^  3'd7; t1_0[3] =  g ^  (r0[d[3:0]] ~^  f[12:11]) ? t1_0 &  c  &&  /* x */ d :  k >> 
      5; t1_0 =  {PU, 6'(16'd41511 >  t1_0), 1'(h >>>  0)} >>>  g[c]; q1 <= 16'd18159 ; end
  reg signed [31:0] m2 [0:7]; always @(posedge clk) begin if (b ? 32'd2993863954 ==  b :  (d	? c :  r0[10:3])
<=  h[14:12]) m2[d[2:0]] <= f1(| g[14:12], r0) ==  + (~| // y + z
  f); q2 <= m2[h[2:0]] >>> 1; end
  always @(posedge clk) begin : b3 automatic logic [47:0] t3_0 = {a, 3'({b}), PU} ~^  (d[2:0] !=  e) %  3'sd2; automatic logic [32:0] t3_1 = a; automatic logic signed [6:0] t3_2 = (b & 
      d)>=  g; begin if (t3_0
      &&  ~| r0 ~^  (f[s3 +: 1] ? h[g[4:0]] :  t3_2)) begin t3_0[7] <<= f1(t3_1, b <  $signed(s3)); t3_1 =  t3_0[41:39]; end else begin begin case (e[1:0] + 1) 1: begin t3_0[33] =  3'b100
      &  $signed('hd0) == 
c >=  t3_2; t3_2 =  f1(a >=  e  <<  k, t3_0 *  (t3_2 <<< 7)); end endcase begin t3_2 =  r0[a +: 2]; t3_1 ^= (c ==  k) >>>  (18 >=  a) <= 
t3_0[s3 +: 3]; end t3_0 =  (h ~^  g) >=  $unsigned(t3_1) %  3; end end end begin if (& (h[24:18] <<<  2) << 
      6) begin case (d[7:5]) -1: begin t3_1[29:29] =  b | 
f; t3_2[4] -= t3_0 %  2 <  d[s3]; end 4'd8, 1: begin t3_1 <<= {h} >  {PS}; end default: begin t3_2[2] =	 - (c >  t3_0); end endcase end end t3_2 =  t5'(d ? 9'sh119 :  2) ? d[d[7:5]] ? k |  f[7:5] :  a :  33'sh158580b76 >>  3; q3 <= {r0} >>>  3 <<   8 ; end
  wire [15:0] z4; wire [7:0] v4; assign q4 = {z4, v4};
  gf107_c4 #(.K(0)) u4 (.clk(clk), .x({12'(3'b111)}), .y(5'b0 ===  a >=  d), .v(v4), .z(z4));
endmodule
