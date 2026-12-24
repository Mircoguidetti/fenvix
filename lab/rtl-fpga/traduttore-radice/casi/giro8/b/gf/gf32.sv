module gf32_c0 #(parameter N = 9, parameter signed [5:0] K = 19) (input clk, input signed [3:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= x - K; assign v = y >>> 1;
endmodule
module gf32(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [27:0] q0, output reg [3:0] q1, output reg [7:0] q2, output reg signed [31:0] q3, output reg signed [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  gf32_c0 u0 (.clk(clk), .x((9'sh122 ^~  e) !=  (a &&  // y + z
  s3)), .y(h), .v(q0[19:0]), .z(q0[27:20]));
  always @(posedge clk) begin : b1 automatic logic [2:0] t1_0 = c[1] *  g >>  1; t1_0 *= (s3[2:2] ? g[d[3:0]] /* x */ :  s3)
*  (e[7:7] <<  6); t1_0 =  ~| 8'd60; case ({a, b}) default: begin begin if (a) begin t1_0 =  (k %  4'she >  (e ? k :  f[d[2:0] +: 3] *  t1_0)) >>  1; end else begin t1_0 =  5 >>  0; begin if ({2{k[c +: 2]}} | 
      c[0:0]% 
      g[c]) begin t1_0 =  (e +  f <  a) >>  2 >>  9; t1_0 =  ~ ({e, e} <<<  3); end else begin t1_0 =  {2'(g <= 
      {4'(t1_0 inside {5, [0:76]}), PU, g}), 2'(b ||  d)}; t1_0 -= t1_0; end end end end t1_0 =  (h ||  (s3 inside {0, [1:38]} ? g[15] :  ! d[7:7]))  <<< 
      9; end 3'd6, 1: begin t1_0[2] =  ! (c <  (h |  b)) ~^  !
      h; t1_0 =  {6'(((k[d[2:0] +: 3] ? b // y + z
  :  d) <  (g[6:0] &&  /* x */ d)) <<  s3), a}; end 2'd2: begin t1_0 =  s3[0:0] &  f >>>  4; end 2'd0: begin t1_0 =  t5'($signed(f[10:3])) *  $signed(g); end endcase begin if ((b %  2 ? k[37:28] :  f) !=  a) begin t1_0 =  k[17:15]; begin t1_0 *= {d}; begin t1_0 =  h >> 
4 !=  s3  <=  ~& (e  >> 
      s3); t1_0[2:1] =  a &&  PI; t1_0 ^= ! (b ^  e |  3'd5) <<<  4; end end end else begin t1_0 =  ~&  (! (8'she1 +  d >>>  2)); end end q1 <= f inside {2, [0:57]} ? c  :  ~& ((18 &&  s3) <<  1) ; end
  always @(posedge clk) begin : b2 automatic integer t2_0 = b <<<  h[d[4:0]]; t2_0[26:17] =  byte'(e[4] ? e :  10) <<<  ((& s3 !=  k) <=  b); begin if (16'd55913 >>  5) begin casex (s3) 1: begin t2_0[6:0] >>>= h; begin if (a !=  (d[a +: 1] >  {PU} &  | d)) begin t2_0[6:3] =  d; end else begin t2_0 =  {PU, h}; end end end -2: begin t2_0[23:14] =	 {d[7:6]}; end 3'b?01: begin begin t2_0 =  $signed({t2_0}); end casex (c) 4'b1xx0: begin t2_0[18:5] <<<= t2_0 ^  & h[14]; t2_0 >>>= t2_0; end 4'b1?0?: begin t2_0 =  k[36:26] ||  {f, 7'(h[d[4:0]])}; end 4'b110?: begin t2_0 =  t2_0%  a; t2_0 &= a; end default ; endcase end default: begin t2_0[26:17] =  {PS} >>>  6; t2_0 =  (a ^~  s3) ==  c[3:3]; end endcase end end t2_0[15] -= f[12] ~^  (c ~^  t2_0 ===  g) >>>  2; q2 <= $signed(h) ; end
  byte w3; always_comb begin w3 = f ==  (b &  e)
      >  (g inside {9, [3:34]}); begin if ((g ^  h) >=  (d[7:7]~^  w3 +  w3) -  (s3 ~^  c)) begin begin if (g[6:1] >>  0 <=  {g[s3 +: 4], 4'({s3, 10'(g ? b :  e[6])})}) begin w3[7:5] =  ~^	(b ? b ===  a :  e >  a) /* x */ /  1; w3[2:1] =  - (g -  w3)
      &  ^ /* x */ w3[6:6]; end end end else begin w3[5] =  a<=  & (4'b101 %  2'd3); end end begin begin begin if (a) begin w3 =  (1 ? c : (g[a +: 4] ===  d) +  w3) +  - f; w3[3:3] =  w3 ^  (w3 ==  b^~ 	d[6:6]) &&  w3; end else begin w3 <<= s3 ===  k // y + z
  |  PU |  k
*  d *  g; end end case (c[1:0]) 2'd3: begin w3 =  c; end endcase w3 =  -  (d -  w3); end end end
  always @(posedge clk) q3 <= w3;
  logic signed [3:0] r4 = 0;
  always @(posedge clk) begin begin begin begin if (a) begin r4[3:2] <=  c inside {3, [1:90]}; end else begin r4 <=  k[37:36] ||  h; r4[0:0] <=  (b ===  b) <=  d; end end end end q4 <= r4 + 1; end
endmodule
