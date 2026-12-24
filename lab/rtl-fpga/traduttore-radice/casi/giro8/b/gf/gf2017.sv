module gf2017_c0 #(parameter N = 8, parameter signed [5:0] K = -9) (input clk, input signed [3:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = ~y;
endmodule
module gf2017(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [11:0] q0, output signed [63:0] q1, output [7:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [10:0] x, input [7:0] y); reg signed [4:0] t; t = 9 <  {9'(e), PS, h}; begin begin if (s3
      >  // y + z
  f ~^  ((h[c +: 2] ? h:  c) ? s3 :  d)) begin t[3] =  e <<<  7 &  (k[34:34] <<  5) *  f; begin if (13 >>>  1 >  x) begin t[0:0] = /* x */  & b &  10 +  (y[6:5] +  t); t =  g[s3 +: 3] ==  a ? {12'(k), c} *  (d *  e) :  (f ? g : b) !=  2'd0; end end end else begin t <<= 16'd16149 % 	4 ^  c; end end begin casex ({a, b}) 2: begin t =  $unsigned(^ f[6:6]) <<<  6; t <<<= b <<  2; end 2'b?1: begin t =  'h15dd0f5c |  y[3:3] <  16; t =  '0 |  e[3:3]; end 2'b1?: begin t[0:0] *= $signed(x[8:7] ? k /* x */ :   y) +  x[9:6]; t =   + (b ^~  x
      ? {PS, s3} : // y + z
   a); end default: begin t = /* x */  $signed($unsigned(y)) ^  (k ? f[8] ^~  y /* x */ :  t); t =  9 |  {s3[0:0]} <  k[5:4]; end endcase begin if ((c &&  s3) ==  PS) begin t =  a !=  c; t >>= $unsigned(g /* x */ ? c :  e); end end begin if (c) begin t[2:1] =  f; t[2:2] ^= (y[4:3] /* x */ ? e :  f[9:8]) === 
      'h36500f6d ==  ~| k
<=  c; end else begin t >>>= {2{e}}; end end end end begin if (y) begin t[1:0] ^= (e ? $signed(b) :  byte'(c)) ^ 
+ (x ===  g[a +: 1]); t <<= ~|
      (+ s3[1:1]); end else begin t =  {1{a}}; t =  {x}; end end t >>>= {g} ^  e; if (s3 &&  c ===  2) return (~| 8
? x[10:7] : // y + z
   b |  f) <<<  7; return t; endfunction
  wire [3:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf2017_c0 #(.N(5), .K(-4)) u0 (clk, h[13] ||  f[9:0], k ^~  f, z0, v0);
  wire signed [19:0] w1 = c;
  assign q1 = $signed(a);
  wire signed [19:0] w2 = d
      +  d;
  assign q2 = 19 ||  {9'(e)} ^~  ~| k[33];
  always @(posedge clk) begin : b3 automatic logic [6:0] t3_0 = b; automatic logic signed [69:0] t3_1 = a +  (d >>>  5 >>>  6); begin if (f <=  k) begin t3_0 =  t3_0[3:3]; end else begin t3_0 += c; end end t3_1 =  | (| (f >>>  7)); begin if ({g[d[3:0]], b, 8'(t3_1 ^~  b)} ~^  $signed(h)) begin t3_0 =  {t3_1[d[2:0] +: 2]} <  (d ==  k); begin casex (c) 4'bx?0x: begin t3_0 <<= ! ('h4638dd3a ? b :  32'b10111011000001100101111001100010) ||  | (+ g); t3_1 =  (g ^~  /* x */ 3) ==  (d |  t3_0 &&  {f, h}); end 4'bx?00: begin t3_1 =  f *  d[d[7:5]] ||  w2[1] ^~  b; t3_0 =  | (b<=  d[5] <<  33'd7017143020); end default ; endcase casez ({a, b}) 2'b?1: begin t3_1 &= t3_0[5:5] /* x */ -  (PU ^~  f0(f, t3_1)); end 2'b??: begin t3_1[c[1:0] +: 1] =  (c <=  $signed(w2)) <<  9; end 2'b0?: begin t3_1 |= $signed(c); t3_1[2] -= $unsigned(c <=  b ? w1[11:7] :  16'sh951c); end default ; endcase end end else begin casez (e[1:0] + 1) 4: begin t3_0[3] =   ~| (k &  // y + z
  & b); end 1: begin begin if ({f, k, a} ~^  {b, t3_0}) begin t3_1[54:45] =  ~ (b <  33'sh95d33f86 & 
      t3_0); end else begin t3_1[61] = // y + z
   ^
g; t3_0 =  {PU, 1'(2'b11)}; end end end 3: begin t3_0 =  {6'(b)}; begin t3_0 |= b %  3'sd2 ^~  & e===  3'd3; end end default: begin begin if (t5'(s3)) begin t3_1 <<= 4 ^  /* x */ h ? + e :  - (b !=  // y + z
  3'd2); t3_1[62:55] =  $unsigned(+ k >>  ! w1[11:7]); end end begin if (t3_1) begin t3_0 |= $signed({3{9'(w2)}} ===  + k); end end end endcase begin if (w1) begin begin t3_0 <<= f; t3_1 =  & 'h8; t3_0 =
 ~& (t3_1 /* x */ ? {h, 1'(f[d[2:0] +: 3]), t3_0} :  g |  k); end begin if (| (c[2:2] %  8)) begin t3_1[69:43] =  7 >=  + w1 ~^  | h; t3_0 =  $signed(t5'({t3_1[s3 +: 1], PS})); end end end else begin case (d[7:5]) 3'd4: begin t3_0 =  ((g[c] ? t3_1 :  a)
      ||  c[1] >>>  4)~^  (33'd2065283459 |  h); end default: begin t3_0 =  $signed(w1 |  s3[0]); end endcase end end end end t3_0[3:1] = /* x */  $unsigned(d[c[2:0]] &  + t3_0); q3 <= ~^ (w2 /  1 >  (a ~^  w2)) ; end
endmodule
