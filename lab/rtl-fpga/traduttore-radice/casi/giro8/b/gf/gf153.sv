module gf153_c1 #(parameter N = 1, parameter signed [5:0] K = 12) (input clk, input signed [32:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y >>> 1;
endmodule
module gf153(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output [11:0] q1, output reg [12:0] q2, output reg [7:0] q3, output reg signed [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input signed [2:0] y); reg signed [15:0] t; t = ^ ((f[d[2:0] +: 1] ||  x) &&  h); t &= (y ? | d :  b) >  a; if (~^ (a |  0)	>>>  (k[s3 +: 1] >>>  6)) return a >=  b
+  '0; return t; endfunction
  function automatic [3:0] f1(input signed [10:0] x, input signed [2:0] y); reg signed [8:0] t; t = (s3 >  t)  %  // y + z
  1 <  d; begin if (e[s3 +: 4]) begin casex (e[1:0] + 1) 4: begin begin if ($unsigned(b
+  (e <<  t))) begin t >>>= b >  & 13; t[5:2] =  k[d[2:0] +: 4]; end else begin t[d[1:0] +: 2] ^= e[5:3] && h &  (s3 ? s3 :  k); t >>= {PU, 1'(| a), PS}; end end end 3: begin case (c[1:0]) -2: begin t *= x[d[2:0] +: 2]
      <<<  5; t[7:0] =  (a >>>  5 ? 1'sh0  &&  PU :  {6'(a), e, PS}) +  (g ===  c); end 1: begin t[3:3] =
 (f[11:1]? 8'sh46 :  c[c[1:0]]) %  7 <= 
      (h !=  t[1:1])  +  (16'sh1432 <  k[s3 +: 4]); t =  {s3}; end 1: begin t =	 ~^ (c >  &	g); end 3'd4, 2: begin t[5:2] >>>= (f !=  s3[2:1]) >  h[22:19] *  y; t =  ((f ? x :  t) !=  h) <  (2 ~^  b) <<  k; end default: begin t =  e ? 3'd1 -  (x ? d :  e) :  {h, c, y}; t *= d /  4'sd5 <=  12; end endcase end 3: begin t =   & $unsigned(f[c +: 2]); begin if (c[3:3] ===  (c[3:3] |  ~& c)) begin t[5:2] *= 5 ? f :  9'sh6c; end end end endcase t =  (s3 |  PU) <= 
2; end else begin t[c[1:0] +: 3] = // y + z
   t; end end t =  f[c +: 3]; begin if (g ? t :  (x[9:4]	? d[d[2:0] +: 1] :  t[4:2]) ==  h[g[4:0]]) begin begin if (33'd1421025127
>>>  3 /* x */ <<<  0 ===  x) begin t =	 b *  e; begin if (h[30:24]
? e :  {k, 9'(PS), 1'(a)} ? $signed('0) :  e) begin t[c[1:0] +: 2] =  $unsigned(y[2:1] <<  3) ? y[2:0] % 
7 <<<  9 :  s3[2:1]; t =  +
(x ~^  32'shc64eb763); end end end else begin begin t[6:5] ^= $unsigned({3{PU}}); end begin t &= {PS}; t += s3 !=  $signed(s3); t =  ~ (b >>>  c) ~^  g; end end end begin if ((x[3:0] ? k :  a -  y) >>  33'd2731245176) begin begin if (signed'(y *  7) +  ((f &  e) +  (h /* x */ >>  8))) begin t =  {PU, PS, 5'(y)} << 
      ~^ /* x */ (a /* x */ >  a); end else begin t |= c ===  b !=  k >>>  0; end end t =  t *  ('h2 /  7 >=  a); end else begin begin if (a !=  'h1 !=  'hd9
<<<  7) begin t = /* x */  e; end end end end end else begin begin if ($unsigned(y)) begin t[3:3] =  20'(k  >  t[d[2:0] +: 2]	<<<  4); t[5] =  $signed(+ k != 
a); end else begin case (d[7:5]) 2: begin t =  c[3:3] ? {4{t}} <<< 
      ~& a :  s3[2:2]; end default: begin t =	 (e[s3] /  16	<<<  8) *  ~| t; t >>>= (11 ||   d) <<<  ('h7 ? a :  8) <=  ~^ g; end endcase end end end end f1 = (b <<<  0 ? '1 :	 20'(d[c[2:0]])) >>  5; endfunction
  logic signed [6:0] r0;
  always @(posedge clk) begin casex ({a, b}) 2'b?0: begin r0 <=  (h[17:12] ~^  g[15:5]) /  4; end 2'bx1: begin r0 <=
       (e -  g[15:14] !=  16'd118) <=  a; r0 <=  b; end -2: begin begin r0 <=  s3[2:2] ^~  s3[2:2]; r0 <=  (h ^~  b) >>>  1; end casex ({a, b}) 3'd5, 0: begin r0 <=  'h36; r0[4:3] <=  f1(g[d[3:0]], g !=  'hc1); end 2'b11: begin r0 <=  d[2:1] <<  5 >>>  5; r0 <=  h ~^  (a
      ==  b) +  b; end 2'bx1: begin r0 <=  ~| (d >=  g) ? ! a :  {a}; end endcase end default: begin case (c[1:0]) 3'd7, 0: begin begin if ((e ^~  10) %  8 ? c ==  t5'(b) :  4'd13 ? d :  ~|	17) begin r0[2] <=  (b &  32'd1353833833) >>> 4; r0[2:2] <=  c; end end end -1: begin casex ({a, b}) default: begin r0 <=  (c >>>  1) -  unsigned'(k[37:31]) ? c /  7 >  // y + z
  e[7:6] : // y + z
   b ==  h
*  g; r0 <=  (! a ? d ? 12 :	 b :  k) &&  $signed(h
/  3); end 2'b0x: begin r0[6:3] <=  (~| f ^~ 	h) << 3; r0 <=  c <= 
      ~& d[c[2:0]] ==  (a ? k :  f); end 2'b0?: begin r0 <=  $signed(9'd206 >>  2); r0 <=  {f, e[5], PS}; end 3'd6, 3: begin r0[6:5] <=  h[24:24]; r0 <=	 g[15:2] ? b &  (c ~^ 	19)
:  d; end 2'b??: begin r0[4:4] <=  -	(^ b); end endcase end 2'd3: begin r0[3] <=  (c -  a >=  1) /  2; begin r0[1:1] <=  ~ d <= h &&  ~|  d; end end default: begin casex (e[1:0] + 1) 3: begin r0 <=  f0(g, $signed(k)); r0 <=  $unsigned({a, e, c}); end 0: begin r0 <=  ^ (d <<<  5 ? {s3} :  b); r0[6:2] <=  c; end endcase r0 <=  a ^  h +  & h; end endcase r0 <=   c; end endcase q0 <= r0 ^ d; end
  wire [3:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf153_c1 #(13) u1 (.clk(clk), .x({g[11:6]} &&  (~| c[c[1:0]] ? c :  b /  8)), .y(9'(k ? s3[2] -  3'd4 :  g +  e[3:2])), .v(v1), .z(z1));
  logic [69:0] w2; always_comb begin w2 = PU *  (e >> 
7) *  + c; w2 >>= s3[1] ==  $signed(g); end
  always @(posedge clk) q2 <= w2;
  logic [7:0] r3;
  always @(posedge clk) begin case (c[1:0]) 3'd3, 2: begin begin if (k) begin r3 <=  f ? e :  (d  &  e[0]) >  (a ||  k[23:18]); casex ({a, b}) 2'bx1: begin r3 <=  f1(k, a) // y + z
  % 	8 >=  /* x */ (e >>  2 ? r0[6:3] :  e); r3[6:5] <=  (h >>>  6	? ~ s3 :  d) &  k +  {2{s3}}; end 2'bx0: begin r3 <=	 c; r3 <=  b; end default ; endcase end end end -1: begin begin r3 <=  d[3]; begin if ((s3 >=  k) >>  w2) begin r3 <=  {h, PU} ==  d; r3 <=  r0; end else begin r3[6:2] <=	 | (~^ g) // y + z
  >  b; end end r3[7:2] <=  $signed(r0); end end default: begin r3 <=  ! 10; r3 <=  h[20:16] >>>  9 !=  g; end endcase q3 <= r3 + 1; end
  logic [0:0] w4; always_comb begin w4 = c[3] >>>  g ===  s3[1:1]; w4 =  (4 ^~  // y + z
  f) +  (b *  g ? k :  e); end
  always @(posedge clk) q4 <= w4;
endmodule
