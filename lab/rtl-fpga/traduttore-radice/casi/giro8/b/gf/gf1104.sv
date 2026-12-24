module gf1104_c1 #(parameter N = 5, parameter signed [5:0] K = 12) (input clk, input signed [3:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y - x;
endmodule
module gf1104(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output [10:0] q1, output reg [12:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg [15:0] t; t = | ('hdd *  (c +  g)); t[12:9] &= {k[24:8], 12'(b -  33'd563148387), PU}; if ({9'(^c ^  k[31:30])}) return t? 'h0 :  h[27:20] >>>  (s3 ||  32'd2160480968); return t; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [7:0] t0_0 = $signed(g ? 'h39 :  f) ^~  b >>  (g[9:9] >  g); automatic logic [11:0] t0_1 = {f[10:7], 8'(4)}; t0_0 -= k[c +: 3]; case (c[1:0]) 2'd0: begin case (s3) -3: begin begin if (h ? f :  s3[2]) begin t0_0 =  f; end else begin t0_1 =  t0_1 +  + h; end end end -2: begin t0_0 >>>= k; end default ; endcase begin if (h) begin t0_1 -= PS <<  2 &  {PU, t0_0[7:7], d[0]} <<<  7; end else begin case ({a, b}) 2'd3: begin t0_0 =  (f /* x */ !=  (b ~^ 
t0_1)) <  k<<<  0; end endcase end end end 3'd7, 2: begin t0_1[7] -= t0_0 -  d; casex ({a, b}) 2'bx0: begin t0_1 =  (s3 ===  c) %  16; end 3'd5, 2: begin begin if (f) begin t0_1 += (f  == h !=  d) -  (d >=  f	>>>  d); t0_1 =  t0_1 >>>  3; end else begin t0_0 =  b; t0_1 >>= t0_1 -  (e >>  3); end end case (c[1:0])  1: begin t0_1 =  (s3 ? PI :  a) >  k >=  'h3; end 2'd0: begin t0_1 ^= {c, t0_0}; t0_0 =  ~& (t0_0[7] ==  (e ===  s3)); end -2: begin t0_0[2:2] ^= {d[7:6], 12'(c -  f[c +: 3])} // y + z
  ~^ 	a /  5; end -3: begin t0_1 <<= 11 <<<  s3 &&  - (b ? PN :  c); t0_0 =  d ? g /* x */ /  5'd9 ==  g :  b  &&  d; end endcase end 2'b10: begin t0_1 >>= b; end default ; endcase end 3'd2, 3: begin t0_0[7:6] =  e +  (h
      ? f :   & t0_1); t0_0 <<<= f; end 2'd1: begin case (c[1:0]) 4: begin t0_1 =  {4{h}} ? + $unsigned(a) :  k  <<<  h[d[4:0]]
<<  7; begin if (b <<  g[13:13]) begin t0_1 =  d *  (11 <<<  /* x */ c <<<  8); t0_0 += g[d[3:0]] <  'h6 ===  a !=  t0_1; end end end -2: begin t0_1 =  {e, 11'(g), k[35:34]}; end default: begin t0_1[6:1] <<<= (8'shb6 >>  5) *  (PU >>>  7); end endcase begin if (& (g >  /* x */ t0_1)
      <<<  t0_1) begin casex (c[1:0]) 2'd2: begin t0_1[11:11] =  9'b111010011; t0_1 =  f0((s3 &&  // y + z
  s3) >>  8, t0_1[a +: 4]); end 2'bx0: begin t0_0[6:4] =  f +  c +  d[d[7:5]] |  {t0_1[10:10], e[c +: 1]} <=  (b >  f); t0_1 ^= a ? d[3:2] /  2 :  3'b100; end 2'b?1: begin t0_1 =  $unsigned(s3 &&  (PU
      && 	t0_0)); end 2'b00: begin t0_0 =  k[a +: 2] %  5 >  f0('1, e); end default: begin t0_0 =  (d[c[2:0]] ===  e ^~  s3) &  t0_1; t0_0 =  h &  8'd253; end endcase end end end default ; endcase q0 <= t0_1 ; end
  wire [7:0] z1; wire [2:0] v1; assign q1 = {z1, v1};
  gf1104_c1 #(5) u1 (.clk(clk), .x(e >>>  8), .y({PU} %  16), .v(v1), .z(z1));
  reg [15:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]][7:0] <= b % 
1 &&  h[4] *  s3; q2 <= m2[h[2:0]] * d; end
  reg [31:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[g[10:8]][15:0] <= k
      / 
      5'd9; if (b) m3[g[10:8]][31:16] <= f[s3 +: 2] ? k[38:30] >  (s3 &&  b) :  (a
||  b) |  // y + z
  c; end q3 <= m3[h[2:0]] + e; end
endmodule
