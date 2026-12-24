module gf157_c2 #(parameter N = 9, parameter signed [5:0] K = 2) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y - x;
endmodule
module gf157(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg signed [7:0] q1, output [27:0] q2, output reg [32:0] q3, output reg [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [10:0] x, input [2:0] y); reg signed [4:0] t; t = {1'($unsigned(b ||  y))}; t =  c[1:1] /* x */ / 	8; if (e[6:0] &&  'h1) return y; return t; endfunction
  reg [15:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[s3][7:0] <= {a, k, 7'(a >  b // y + z
  ===  ~	k)}; if (b) m0[s3][15:8] <= {b}; end q0 <= m0[s3] >>> 1; end
  reg [32:0] r1;
  always @(posedge clk) begin casex (d[7:5])  3'bx?1: begin r1[7:5] <=  $signed(~^ f ? g :  d >  b); end 3'b?xx: begin begin if (g ^~  (g
&&  {PS, c})) begin case ({a, b}) default: begin r1[31] <=  + f; end 0: begin r1 <=  e ===  unsigned'(c[3:2]) ===   ({1{c}} ||  9'sheb); r1 <=  4'(- (~& PU)); end 0: begin r1 <=
 (e ? s3[1:0] :  d[4]) >>  4==  ~|
      (~ 'h6f99511a); end endcase begin r1[7] <=  h[13:6]; r1 <=  h; r1[31:31] <= // y + z
   5'd5; end end end r1 <=  ~ k >  d & 
k
==  c <= 
b; end 3'bx??: begin r1 <=  f[12:7]; r1[20:18] <=  f[0]; end endcase q1 <= r1 + 1; end
  wire [7:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf157_c2 #(16) u2 (clk, 2, (e ~^  9'b11001)	-  // y + z
  a, z2, v2);
  always @(posedge clk) begin : b3 automatic logic [47:0] t3_0 = d ~^  e; automatic logic signed [6:0] t3_1 = 20'({k[32:7]}); t3_0[46:45] &= s3[2:2] %  5; begin t3_1 <<= b; begin if (a
? | 9'b1110001 :  d ^~  c[2:0] ||  /* x */ 33'sh162c43cb5 >  h) begin case (c[1:0]) 2'd3: begin t3_1 =  s3 *  (s3 ^  PS ? k :  e); t3_1 =  r1; end 4: begin t3_1 =  (t3_0 >>  e) *  ~| e; t3_1[5:4] =  (('ha1 ? r1 :  h) /* x */ ? g[1] &&  t3_0:  c)  +  /* x */ d; end default: begin t3_1 =  b +  k ^~  r1 /* x */ <  ~| s3[2]; end endcase begin if (|  t3_0 >  (k |  b) -  s3) begin t3_1 ^= (d ~^  e[7:6] |  f[10:4]) %  2; end end end else begin t3_0 =   (g  ^  g
? s3 :
 s3)
      ~^  // y + z
  $unsigned(s3 /* x */ ? g :  s3); end end end t3_1[5:3] &= f[11:11] ? f :  g ^~  7; begin casex (c[1:0]) 2'b?1: begin begin if (& (~| e)) begin t3_0[d[1:0] +: 3] =  9'b100101110; end end end 3'd6, 1: begin begin if ((g ==  h) >  h && ~ 32'd313011679) begin t3_0 =  k[18:9]
/  16; t3_0 -= (a <  c) <<<  4; end end case (s3) 4'd13, 3: begin t3_0[37:31] |= ~| (&e); t3_1 <<<= d; end 3'd1: begin t3_1 =  (10 ~^  11 ? 2'd1 ==  c[2] :  d[7:7]) ===  8'd82 +  k[11:5]; t3_1 =   (h[28:22] >=  32'b11011100100110110101111110001 ||  g[13:4] |  32'd785695793)	<<<   15; end 4'd4, 3: begin t3_0[c[1:0] +: 4] =  g[15:13]; t3_1 =  f /  3'sd2; end 3: begin t3_1 =	 (g <=  g
      <  (b ~^  b)) /  5; t3_0 <<<= $unsigned(c) *  (a >>  k[39:37]) <<<  2; end default: begin t3_0 >>= t3_0[41:9]; end endcase end 2: begin t3_1 <<= PS + 	13 >>  (t3_0[38:4] ? g[c +: 4] :  c[3:2]); end 2'b??: begin casex ({a, b}) 2'bx?: begin t3_0 =  g ? s3[0] >> 1 :  8'd0 +  '0; t3_1 =  (+ r1 ||  t3_1) ^~  s3; end 2'b1?: begin t3_1 =  ~& $signed(r1[9:1]); t3_0 =  e +  e[7:7]; end 2'b1?: begin t3_1 =  $unsigned(h === 	PI); t3_0 ^= (a // y + z
  <  // y + z
  f)  %  3 -  f; end 2'd2: begin t3_0 =  (~&33'd1280033905 ==  k % 4'sd5) *  (h	+  /* x */ e); t3_1[5:4] =  d >  |  t3_0; end default: begin t3_0 =  $unsigned(h) <=  ~& (c %  5'd9); end endcase begin t3_1 =  e !=  + (s3 <=  t3_1[4:3]); t3_1[3:3] =  {11'(r1[15:13]), PS} >  g[c]; t3_0 <<<= t3_0 ? a // y + z
  :  | d[7:5] ? 3'd1 :  14 ==  s3; end end default: begin begin t3_0[9] =  k[17] *  a /  8 ? t3_1 + s3 :  c ||  5'd20; t3_0 >>>= ~ 4'(r1 ==  5); t3_1 ^= a ^  b !=  s3-  c; end t3_1 =  $unsigned(r1 *  s3[0]) *  (g[12:12] *  // y + z
  a +  (t3_1 &&  t3_0[47:26])); end endcase case (d[7:5])  4'd14, 0: begin begin if (~^ ((t3_1 ^  b) >>  6)) begin t3_1 =  ~^
      a; t3_1 =  ^ t3_1 <=  ~& e[c[2:0]]; end else begin t3_1 =  {f} % 3'sd2; t3_1 =  {10'(| b &  b +  // y + z
  'h36ca5533)}; end end end 3'd2: begin begin if (+ b) begin t3_1 <<= d[d[7:5]] ||  g[c]; t3_0 += (19 << 
      9 ===  f) *  (e >  e); end end end 3'd3: begin casex (c) 4'd14: begin t3_0[4] =  $unsigned(g /  2); end endcase t3_0[32:2] =  (h[18] < 
      5) >>>  (8'd165 <<<  2); end endcase begin if (f0(f, e[5:4]) ||  33'b100101100010101111001001101101) begin begin t3_1[1:1] &= t5'(g ? g +  10 :  f||  h[g[4:0]]); t3_1 += (f0(e, g[10:1]) ==  c) >=  $unsigned(b) / 	4; end t3_0 = // y + z
   r1>>  t3_0[46:45]; end end end q3 <= (t3_0 != 	(e !=  t3_0))
>>  1 ; end
  always @(posedge clk) begin : b4 automatic logic [69:0] t4_0 = ~| // y + z
  k[38:18]; automatic logic [7:0] t4_1 = (c[c[1:0]] ~^  33'shd541b37d) ===  s3 <<<  3; t4_0 >>= ~| (e &  r1 ===  k); t4_1[3:1] =  c; q4 <= (d ~^  f) <<  6 ^  g[15:3] ; end
endmodule
