module gf1169(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [3:0] q1, output reg [12:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [3:0] x, input signed [7:0] y); reg signed [8:0] t; t = 4'(g[11:5]) +  h; t =  y[7:7] ^~  & b |  19 ===  // y + z
  (c ==  x); if (a &&  g) return {4{g}} /* x */ >=  t[3:1] -  b; return t; endfunction
  function automatic signed [9:0] f1(input [10:0] x, input signed [2:0] y); reg signed [15:0] t; t = t[7:7] ? x :  3'sh5 ? 8'd24 :  h[6] &  h; begin if ((t &  (y &&  h[15:3])) ===  d[c +: 1]) begin begin if (a
      ==  $signed('1) ^  k) begin begin if (& 33'shaf21fef3 *  s3 >>  8) begin t |= a	<=  (t[7:0] /* x */ >  3'd4) >=  {PS, t[13:1]}; t <<<= (c ? f :  b) -  (k||  a); end else begin t *= k; t[15:15] =  ~& e; end end begin if (x &  ~ k ? {x[9:9], 8'(e), h} !=  a :   t[15:9] <<  0 !=  d *  f[12:5]) begin t[14:12] |= ^ (~
12)	? b /* x */ :  '1; end end end else begin t =  $unsigned(PU) &&  {PU}; end end end end if ((e ? c <<  0 : // y + z
   e) != 
(h[24:10] ===  e)) return k <<<  3; return t; endfunction
  logic signed [11:0] r0 = 1;
  always @(posedge clk) begin r0 <=  g[14:14] >  0; q0 <= r0 + 1; end
  logic signed [3:0] r1;
  always @(posedge clk) begin begin begin if ($unsigned('h67)) begin r1 <=  c -  t5'(f); casez (c[1:0]) 2'b00: begin r1[2:1] <=  (h &  r0) <<<  2'd1; end 2'd3: begin r1[1:0] <=  $signed($unsigned(d[0])); r1[3:3] <=  a; end 2'b??: begin r1 <=  ((r0 ^~  g[d[2:0] +: 2]) // y + z
  ===  /* x */ b) >>>  /* x */ 7; end default ; endcase end end r1 <=  (e ^~  (f
      ? 3'd4 :
 d[6:6]))	+  & e; end q1 <= r1 + 1; end
  always @(posedge clk) begin : b2 automatic byte unsigned t2_0 = e // y + z
  ? a >>>  // y + z
  5 : /* x */  f -  (r1 <  h); begin if (g[6] // y + z
  |  {2'(2'd3), PU, r0[7]} |  g) begin case (c[1:0]) 2'd0: begin case (d[7:5]) 4'd9, 1: begin t2_0[2] =  ! f; t2_0[c[1:0] +: 1] =  | (b ~^ 
      t2_0) ^  t2_0; end 3'd4: begin t2_0 =  f0($signed(t2_0), s3 |  f[4:2]); end 4: begin t2_0[2] =  f0(r1, f) ||  // y + z
  k; t2_0 =  8'd185; end 3: begin t2_0[2] =  d |  PI &&  ~| (g[10:5] - 
s3); end endcase t2_0 >>= {c, g}; end default ; endcase end end t2_0 =  (k ? b :  t2_0) ==  e; t2_0 =  (e >  a) -  a <<  5; q2 <= (d &&  {f}) <<< 
7 ; end
  always @(posedge clk) begin : b3 automatic logic signed [0:0] t3_0 = 9'd10	/  2; begin if ($signed(g) ||  f) begin t3_0 =  (e *  e	^  s3[2:2] <  r1[c[1:0]]) <  h[13]  /  4'sd5; begin if ((r0[10:0] > 	k >>>  d[6:1]) >>>  (b ? h :  c)) begin t3_0 *= f[a +: 4]; t3_0 =  f >>>  4 <<  3; end else begin case (s3) 4'd5, 0: begin t3_0 >>= '0; t3_0 =  4'(13 >  17); end -1: begin t3_0 =  c  >>>  8 ? {PS} &  d :  - // y + z
  s3  +  ~^ g[14:12]; t3_0 =  (f0(8'd196, s3) ||  // y + z
  c[3:3] +  b)
===  b; end default: begin t3_0 =  d >>  3; end endcase begin if ({PU}) begin t3_0 =  {f, d, a}; t3_0 += (r1[2] !=  c) <<<  t3_0 |  ^ // y + z
  b; end else begin t3_0 =  e ? t3_0 :  b ||  k
<=  f; t3_0 *= (r0[11:11] <  s3[1:1]) <<< 9; end end end end end else begin begin if ({c, g}) begin t3_0 <<<= ^ k; begin if (r0
      * $signed(f)) begin t3_0 >>= ~| (s3 ? a :  f[s3 +: 3]) ^  r1 *  g; end else begin t3_0 =  $unsigned(d) <<  8; end end end end t3_0 =  (c ^  r1) &  (d ^~  e)	? f !=  c :  b >>  2 ||  8'd0 <  r0; end end t3_0 =  20'(r0); q3 <= PI >  (~| k[s3 +: 2] <  (17
      >= 
h[13])) ; end
endmodule
