module gf33_c3 #(parameter N = 9, parameter signed [5:0] K = 11) (input clk, input [8:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x - K; assign v = x % 5;
endmodule
module gf33_c4 #(parameter N = 8, parameter signed [5:0] K = -5) (input clk, input signed [3:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = x % 5;
endmodule
module gf33(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [31:0] q1, output reg [31:0] q2, output [23:0] q3, output [23:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [7:0] m0 [0:7]; always @(posedge clk) begin m0[c[2:0]] <= c >>>  6; q0 <= m0[s3] * d; end
  logic [31:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else begin begin if (c ^~  !
(h +  h[31:29])) begin begin r1 <=  a ^  a >=  e; end casex (c)  4'b00?1: begin r1[30:4] <=  9 <<  4; end 5'd21, 1: begin r1 <=  $signed(d)	===  $signed((e[2] <=  g[10]) /  f[d[2:0] +: 2]); r1 <=  ~| (b ==  1'sh1) -  c; end 4'b1x1?: begin r1 <=   d %  // y + z
  ~| (16 ? h[c +: 1] ? c :  f[9:9]:  d); r1[d[1:0] +: 4] <=  ! // y + z
  (a &  c) &&  s3 >  g; end endcase end end end
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic signed [7:0] t2_0 = k; t2_0[7] =  a >  f[12:10] |  unsigned'(c); begin t2_0 = // y + z
   a inside {8, [1:61]}; begin t2_0 =  r1[31:22]; end begin if (| (e^~   t2_0 inside {7, [4:41]} ~^  10)) begin begin if (({f[12:10], f} ? b :  k >>>  1)  >>  9 <<<  7) begin t2_0[1:0] = /* x */  ~| e; t2_0[d[1:0] +: 4] <<<= {1{g}} ? b &  f ===  (a ==  f)
: b >>   $unsigned(h *  s3); end else begin t2_0 =  d <<<  r1 &  t2_0[7:7] %  16 <=  // y + z
  t2_0 ==  ! (t2_0 &  k[31:0]); end end begin if (1'd0) begin t2_0 = /* x */  {PS, a} >= 	signed'({t2_0, t2_0}); end else begin t2_0 =  + (+ (e ^~ r1 ==  g)); end end end else begin begin if (k) begin t2_0 =  g >>>  d; end else begin t2_0 -= k; t2_0 ^= s3 %  2 <=  (3'd3 <<  s3 >=  ('h3 ==  14)) + b; end end end end end t2_0 =
 {7'(b), g[15]}; case (e[1:0] + 1) 0: begin begin if (e) begin case ({a, b}) -1: begin t2_0 =  (16'shb85a /  (a * 
      g[12:12]) ? + // y + z
  (^ r1) :  a) >>>  8; end 7: begin t2_0 += c[2:0]; end default ; endcase end else begin begin t2_0[1] =  c +  ^ (t2_0[5:0] !=  e[0:0]) ? k |  (d ? ~& f
:  c[1:0]) :  r1[d[2:0] +: 3] /  /* x */ 3; end casex (s3) 3'b0x0: begin t2_0 |= d[s3 +: 3] >>  (s3 <=  h) >>  /* x */ 3 >=  k; end default: begin t2_0 =  h !=  $signed(4'(c)) ~^  ^ b; t2_0[c[1:0] +: 2] *= c <=   19; end endcase end end end 2: begin t2_0[6] =  r1 &&  /* x */ d[6:3]; end 2: begin t2_0[d[1:0] +: 4] =  ~| (d[d[7:5]] <<  b) +  f[d[2:0] +: 4] <<  4; end default: begin begin if ({h, PS, e}) begin t2_0 =  b inside {8, [1:16]}; end end t2_0[5] <<<= (r1[27] -  f !=  e[7:6] ==  33'b101011100001011110011101011111101) >  g[d[2:0] +: 3]; end endcase q2 <= e	<<  h ; end
  gf33_c3 #(.K(33'sh1f2740a3b)) u3 (clk, r1[g[4:0]] ? 9'(k[38:13]) :  & ((r1 &  c) *  (b >  f)), -	g, q3[3:0], q3[23:4]);
  gf33_c4 #(.K(4'b1101)) u4 (.clk(clk), .x(g), .y((h <  4 >>>  & 'h32) %  16), .v(q4[19:0]), .z(q4[23:20]));
endmodule
