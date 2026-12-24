module gf1176(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [63:0] q1, output reg [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input [2:0] y); reg signed [15:0] t; t = ($unsigned(1'sh0) &  x[d[2:0] +: 3]) <  (h &&  4'sh6); case (d[7:5]) 4'd11, 0: begin t =  (b  %  4'sd5	? h[8] :  h)
      /  3'sd2; end default: begin t =  e[7] |  h; end endcase t[0] =  0 ? d  :  g; t ^= g; if (signed'(unsigned'(d && 
g))) return 4'b1000; return t; endfunction
  function automatic signed [9:0] f1(input signed [10:0] x, input [2:0] y); reg [15:0] t; t = x ^~  k	>>  (a !=  a); t >>= ! // y + z
  (2'sh0 +  20'(0)); t &= d |  (h |  h[24:20]) -  ('hd6 &  d[d[7:5]]); f1 = 9'(5'b1100) // y + z
  ? y :  t; endfunction
  logic [47:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else r0 <=	 f0(g, ~ f)
      *  ('0 ==  (b  !=  d[2:0]));
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic logic [6:0] t1_0 = $signed(33'sh1edfd0b35 ^ 
c[3:3]) ^~  e; automatic integer t1_1 = (e[d[2:0] +: 4] ^ 
      2) >=  r0 >  b; automatic logic signed [47:0] t1_2 = (k <<<  c ? | g[c] :  ~ c) | 
      int'(e) ~^  - e; begin begin t1_0[6] ^= (b ? h[15:14] :  c[1]) - 	(b !=  b) &&  4'sha; t1_2[6] =  b <<  g[a +: 1] ? a >>>  1 :  4; t1_2 =  c *  (t1_0[4:0] &  h)	>>  $signed(h); end t1_2 =  (s3 ==  // y + z
  h? $unsigned(14)  :  k[a +: 1]) ^~  4; begin if (b>>  1 >  f) begin t1_0 =  ~ (t1_1 ^  g[s3 +: 3] <<<  8); t1_2 <<= f; end else begin t1_0 >>= d  -  ! r0 &&  (e[s3] ? 5'd22 :  t1_2 >=  f); end end end t1_2 =
       s3 %  16 ==  c; q1 <= + (g ? ^ t1_1[28:21]  :  9'(h)) ; end
  bit signed [9:0] r2;
  always @(posedge clk) begin r2 <=  a <  $unsigned(a); q2 <= r2 ^ d; end
  reg [6:0] r3;
  always @(posedge clk) begin begin if ({b, 11'(g[12:10]), b} ~^  c) begin begin if (int'(e + 
r2 ===  c[3:2])) begin r3[5:5] <=  g *  g ? r0 ? b ? f :  r2 :  h ===  5'd23 :  s3; r3 <=  r0[26]; end end end end q3 <= r3 ; end
endmodule
