module gf2056_c0 #(parameter N = 3, parameter signed [5:0] K = 15) (input clk, input [32:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = K + y;
endmodule
module gf2056(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [6:0] q0, output reg [7:0] q1, output reg [12:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = $signed(h); casex (s3) 3'bx11: begin case (e[1:0] + 1) 3: begin begin if ((2'sh1 ? x &&  a:  f) <  b) begin t >>= - x <=  (f ? d[d[2:0] +: 1] :  {x, 6'(h[g[4:0]])}); t[4:4] =   $signed(~^ k); end else begin t >>>= a; t =  y ^~  /* x */ s3 >>>  1; end end end 4: begin t[3:2] =  ({4{PU}} ===  (c[c[1:0]]	~^  y[2])) %  /* x */ 5; begin if ($signed('0) >=  (x /  2 ? h[d[4:0]] ~^  e :  c[c[1:0]])) begin t |= s3 ^~  k[a +: 4] >  c; t &= (g ~^  e) %  16; end end end 4: begin t[2] = // y + z
   9'd206 ||  x ||  d; end endcase t =  e ===  y *  (d[c +: 2] ^~  g[c]); end default: begin begin if (| g ||  3'd0 ||  t) begin t[1] =  g /* x */ <=  a -  s3 ~^  a; end end end endcase begin if (a) begin casez ({a, b}) 2'd1: begin t[2] =
 t[1:1]; end 2'b0?: begin case (s3) default: begin t[2] >>= e; t[1:1] =  ~& x[1:0]; end 4'd13, 2: begin t =  h <=  + {4{d}}; t[1] =  (b ===  2) <<  7; end endcase casex (d[7:5]) default ; 3'b?0x: begin t =  ($signed(a) ? 4'b11 ==  b :  f[4:4] >>> 9) ? s3 :  y[c[2:0]] <  5; end endcase end default ; endcase end else begin begin if ((d===  {3{PU}})
      <<<  1) begin t[4:3] <<= - (y ? k[1] :  y[7:7] *  t[4:4]); end else begin t -= b +  (k &&  c[1]); end end end end begin if ($unsigned(PS ^  // y + z
  d[s3 +: 1])) begin case (e[1:0] + 1) 3: begin begin if ({4{PU}}) begin t >>= t ^ {PS, t}; t =  t; end else begin t[3:0] =  y ==  (y &  2'd1); end end end 2: begin casex ({a, b}) 3'd4, 3: begin t += y%  3; t[4:2] =  h !=  c; end 2'b0x: begin t =  (f |  y[d[7:5]]) >>  y; end 2'bx1: begin t =  a; end 4: begin t -= ((t /* x */ || 	e) &  (2'b11 &  f)) -  (1 ? k /* x */ :  9'sh1c); t[3] =  {4'(^ (d || 
      x)), k, 5'((s3 <=  c) -  c)}; end default: begin t =  ((h ? h : // y + z
   t) ^  y
>=  g) %  5; t += $signed(f ? 9'sh156 /  1 :  d -  b); end endcase end endcase end else begin t =   ~| (+ (h <<<   9)); begin if ((PS <<<  8 <  (f[d[2:0] +: 2] ^  16'sh9f73)) >>  1) begin t =  {b, b}; end else begin casex ({a, b}) 2'bx0: begin t[3:3] =  d /* x */ %  3'sd2; end 2'b1x: begin t =  t /  3; end 2'b?0: begin t >>= t >=  {3{PU}}; t =
 g -  x; end -3: begin t =  8'b10010011  &  c[c[1:0]] &&  a; t = g ? c ^  s3[2:1] :  PU; end default: begin t =  k[39:39] ||  (a ? h ===  17 :
       {PS, s3}); t[3] =  h[13]; end endcase end end end end f0 = 4'(a); endfunction
  wire [3:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf2056_c0 #(.K(1'sh1)) u0 (.clk(clk), .x(4'd10 << 2), .y(g[a +: 4] ===  f[12:9] ? ! g ==   d : // y + z
   f), .v(v0), .z(z0));
  always @(posedge clk) begin : b1 automatic logic [69:0] t1_0 = s3; automatic logic signed [2:0] t1_1 = f0(h%  7 ||  h[28:27] -  1, h >=  g ===  g); automatic logic [2:0] t1_2 = b *  (f ^  2'd1) // y + z
  | 
f; casez (c) 4'b?00?: begin case (s3) 5: begin begin if (f ? t1_0 :	 d[d[2:0] +: 1]) begin t1_2[2] =  s3; end else begin t1_2 =  {b}; end end end -2: begin case (e[1:0] + 1)  4: begin t1_2 =  f; t1_1 &= & a >  k ||  k |  signed'(g); end 2: begin t1_0 =  + (~& b) ==  $signed(a ^  s3[0:0]); end endcase t1_1[0] =  s3[2:2] >>>  2; end 3'd2: begin t1_0 =
 t1_1 >>>   8; t1_0 =  t1_0[64:64]; end 3'd3: begin t1_0 =  (g ? t1_1 :  h)? (e |  b)	%  5 :  s3[2:2] ? g *  33'd8240485017 :  b ? c :  t1_2; end default: begin t1_1 >>>= (a || k) <  c[3:2] >  (h >=  c <<  // y + z
  3); end endcase end 4'b?0??: begin t1_1 &= - (g[8:6] /  3'sd2)
===  (e &&  f)<= 	10; begin if (33'd4406613109 ? unsigned'(4'she) :  t1_2 >>  7) begin begin if (-  (~| t1_1)) begin t1_0 =
 {f[1:0], 9'((33'sh1f9272155 ? s3[2:2] :  '0)|  // y + z
  b  !=  t1_2), t1_1}; end else begin t1_0 ^= f0(t1_0[s3 +: 2], t1_0) ? 16 // y + z
  :  $unsigned(a); t1_1[2:0] += a; end end end else begin begin if (4'(h[25])) begin t1_1[1:0] <<<= ! (& 8'd167) >=  (c ^~  // y + z
  e &&  13); t1_0[c[1:0] +: 1] =  ('0 ? PN :   s3) %  3'sd2; end end t1_0 =  (a ? f[5:4] :  f)<<  // y + z
  (g<=  t1_1[0]) ? f[12:11] / 	2 :  {b}  ? ~^ t1_0 :  $unsigned(g); end end end default: begin t1_0[69:48] >>= PS ^  g<<<  (c >=  g); casex (s3) 3'bx0x: begin t1_1[2:1] ^= + (~& (h || 
      e)); t1_2 =  t1_1 ~^  (3'sh3 |  t1_0); end 4'd4, 2: begin case (d[7:5]) -1: begin t1_0[d[1:0] +: 2] <<= e; end 4'd7, 1: begin t1_0[37:28] =  byte'(g); t1_0[d[1:0] +: 4] -= t1_2 >=  (g!=  (g ===  h)); end 3'd4: begin t1_1[2:1] =  t1_1 + 
      a ~^  k[s3 +: 4]; end -2: begin t1_2 =  {PS, PS}; t1_2 += (d[c[2:0]] ? c :  s3) ^  t1_1 ? t1_1[1:0] |  c : /* x */  ~ b ? s3 :  18; end default: begin t1_1[2:0] += (d &&  15)  <<<  c[3:2]; end endcase case (s3) default ; 3'd0: begin t1_1[0] += b -  t1_0; t1_1 >>>= {8'(t1_0[a +: 3]~^  f), h, c[3:1]}; end 4'd8, 2: begin t1_1 =  16'd34977 <<<  7 >=  /* x */ e[7:4] ~^  s3[1] > 
g; t1_2 &= b *  a; end endcase end 2: begin begin t1_2[2] >>>= d[7:6] *  PU; end end 3'b?xx: begin t1_1 =  d[1:0]; end default ; endcase end endcase t1_1 =  h %  1; q1 <= $unsigned(a &&  s3) &&  d ; end
  reg [3:0] m2 [0:7]; always @(posedge clk) begin m2[s3][1:0] <= k; q2 <= m2[c[2:0]] ; end
  reg signed [3:0] m3 [0:7]; always @(posedge clk) begin if ((b ==  '1) +  (b <=  b) |  f) m3[d[2:0]] <= h; q3 <= m3[h[2:0]] ; end
endmodule
