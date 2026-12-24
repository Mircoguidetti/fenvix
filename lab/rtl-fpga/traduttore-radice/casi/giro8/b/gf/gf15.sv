module gf15_c0 #(parameter N = 2, parameter signed [5:0] K = 14) (input clk, input [7:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y >>> 1;
endmodule
module gf15(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [35:0] q0, output reg [12:0] q1, output reg signed [32:0] q2, output reg signed [12:0] q3, output reg signed [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  gf15_c0 #(14) u0 (.clk(clk), .x($unsigned(& f <=  c !=   16'd21058)), .y(f), .v(q0[19:0]), .z(q0[35:20]));
  reg [7:0] r1;
  always @(posedge clk) begin r1[2] <=  12  >>  3  >>>  5; q1 <= r1 ; end
  reg [6:0] r2;
  always @(posedge clk) begin begin if (e /  5) begin r2[0] <=  ((g[c +: 3] &  r1) <  (a inside {2, [5:86]})) >>>  3; end else begin casex ({a, b}) 3: begin r2 <=  s3 inside {8, [4:20]} ^~  8'sh3b; r2 <= (h &  signed'(b ? c :  e)) <<<  (a inside {3, [4:67]}); end 2'b0?: begin r2 <=  (r1[s3 +: 3]
||  r1) !=  (32'b10101110100100111101010001111101 ||  | a); end 2'b01: begin r2 <=  {3'(! 8'd73 *  (33'sh14dec4698 ? c[1] :  b // y + z
  <<  g))}; r2[6:1] <=
       ^ {4{f}}; end default ; endcase begin if (~ (f >  $unsigned(d))) begin begin r2 <=  b inside {3, [3:69]}; r2 <=  ~ g |  d >=  {r1[7:7], b}; r2 <=  | a *  // y + z
  (h >=  c) +  (r1[6:6] -  + 15); end end else begin r2 <=  r1[7:0] ? {4{s3}}*  (t5'(k) ||  ~&
r1[d[2:0] +: 2]) :  c; end end end end q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic logic signed [2:0] t3_0 = r1 inside {5, [4:17]}~^  ~| (- 19 |  s3); automatic logic [2:0] t3_1 = ^ (2'd3 ? 1'b0 ? s3[1:1] :  'h37 :  a  >> 
      7) ~^  ({1{10'(r2[5:5])}} ^  e[7:2]); begin if (PS <<<  0) begin case ({a, b}) 2: begin casez (d[7:5]) 3'b10?: begin t3_0 =  ($unsigned(g) ~^ 
      $signed(| // y + z
  b)) &  r2 <  'h92 !=  (r2 ? k :  c inside {1, [5:40]}); end default: begin t3_0 =  b *  ('h7 *  t3_0[0:0]); end endcase begin if ({3'(0 <  // y + z
  32'sh2e6d494)}) begin t3_1 =   $signed(a); end else begin t3_1[0:0] >>>= (r2 inside {6, [4:84]}) <<  // y + z
  (t3_1!=  a) *  1'sh0; t3_0 =  ~^ a; end end end 3'd2, 0: begin t3_1 =  t3_1  &  ((e /* x */ ? s3[1:0] :  r2[0:0]) ? 2 :  k) <  b /  4; end 4: begin t3_1[0:0] = /* x */  ((20 |  f[12:10]) >=  t3_1) /  7 >  k[a +: 3]; begin t3_0[1:1] |= (r2 - 	g[d[3:0]] >>  7) /  4; end end default: begin case (e[1:0] + 1) 3: begin t3_1 >>= f inside {1, [0:6]} ? d :  $unsigned(10) ||  k ? h[1:1]
% 	18 ==  h :  11; t3_1[0] &= $unsigned('1) >  t3_1 <=  c |  !	(s3 &&  d); end 0: begin t3_1 =  signed'(g); t3_0[0:0] += k[38:26] <<<  a >=  (d inside {3, [0:6]}); end 0: begin {t3_1, t3_0} =  r2; t3_0[1] =  t3_1; end default: begin t3_1 |= t3_0 >  (g // y + z
  -  k / 16 |  t3_1); end endcase case (e[1:0] + 1)  1: begin t3_1 =  k; t3_0 =	 {t3_0}~^  (t3_1 %  1 &&  signed'(c[1:0])); end 2: begin t3_1 =  g; end 0: begin t3_0 ^= $signed(t3_1); t3_1 &= 2'd1; end endcase end endcase begin if (s3) begin begin if (b |  (h inside {9, [4:52]}) /  5) begin t3_0[2:2] =  a; {t3_1, t3_0} =  e[6:5]; end else begin t3_0 &= (2'd1 &&  f[11:4]) ^~ 
      t3_1 ? r1 %   7 ? r2 ~^  PN ||  f[2:2] :  4'b110 :  (g[d[3:0]] // y + z
  >>  2 ^  // y + z
  k) >  | $unsigned(t3_1[0]); t3_1 =  (b ? h :  {PS} !=  r1 %  5) &&  ^ b; end end end end end else begin t3_0 =  s3; end end t3_1 =  + e[c +: 4]; t3_0 <<= (t3_1[2:2] >>>  0 ? -(& a) :  {8'(g[11:7] >>>  16'b1010011010000011), 7'({s3, a}), c}) ? {3'(3'd6), 5'(s3)} >  a ? r1 :   {4{f}} :  r2; t3_1 =	 ~& ((r1 ? ~ a : 6 &&  b)? g[5] :  byte'({d})); q3 <= r2 ; end
  always @(posedge clk) begin : b4 automatic logic [7:0] t4_0 = {a, g, e[0:0]} <<  /* x */ 3 // y + z
  ^  b; automatic logic [32:0] t4_1 = d[7:7] inside {2, [1:12]}; begin if ($unsigned(t4_1)) begin begin if (~| (d >>  r1) -  ({d, f, r1[6:6]} !=  (g ==  (s3 ===  t4_0)))) begin t4_1[29] =
 r1[6:2] <<  2 >>  1; end else begin t4_1 =  ! r1 /  4; end end case (e[1:0] + 1) 2: begin t4_1[29] <<= d; end default ; endcase end end case (s3) default: begin t4_0 =  $unsigned(~| (k >> 
7 ~^  t4_1[c +: 1])); end 3'd7: begin t4_1[10] =  ^ // y + z
  (r2 !=  byte'(14 ===   h[29])); end 4'd4, 1: begin t4_0[4] =  (13 ? - 8'd208 :  PS) <<<  3 ^   '0 >>>  2; end endcase begin if (t4_0) begin t4_0 -= h  >  ~| (t4_0 +  /* x */ a); t4_1 = // y + z
   r1 inside {0, [3:14]}; end end q4 <= k[32:30] /* x */ +  (s3 >=  d)
      %  16 /* x */ ? e :  (c  ||  d) %  2 ; end
endmodule
