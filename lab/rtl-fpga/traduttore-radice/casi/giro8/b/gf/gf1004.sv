module gf1004_c0 #(parameter N = 7, parameter signed [5:0] K = -17) (input clk, input signed [32:0] x, input [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf1004_c2 #(parameter N = 8, parameter signed [5:0] K = -19) (input clk, input [32:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf1004(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [23:0] q0, output reg [12:0] q1, output [10:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input [7:0] y); reg signed [15:0] t; t = 13; t[15:10] >>= k; t <<<= {d, PS, 8'(b)}; if (d <<  7 ~^  {t}) return ((f <= 
      a) <<  0) +  a; return t; endfunction
  function automatic [3:0] f1(input signed [10:0] x, input signed [7:0] y); reg [8:0] t; t = $unsigned(k <<<  8); t =  (g >>>  h ? b :
 t[a +: 4])
<<  8; t[5:4] *= $signed(c) &&  4'b111; begin if (5'b11100 &  +s3[0:0] <<<  4) begin case (s3) 0: begin t[8:7] =  ! // y + z
  b <<  4 === 	($unsigned(g[15:12]) // y + z
  |  /* x */ e[7]); end -2: begin case (c) 5'd19, 3: begin t[d[1:0] +: 2] <<<= a; end default: begin t[d[1:0] +: 3] =  {PU, 11'(b ? x :  e)} >>  t /  4; end endcase end 3'd2: begin begin t ^= a; t =  t[s3 +: 1] <=  (t <  f ^~  h ===  d); end begin if (9 ~^  | {PS}) begin t =
 h ? d :  (b |  a) <<<  /* x */ h[d[4:0]]; t >>= unsigned'({4{3'(h[0])}} ^  a); end else begin t[2] =  ~ // y + z
  f[6]; end end end 3'd6: begin case ({a, b}) 3'd6, 1: begin t =
       a; end 2'd0: begin t |= a <  f; end -3: begin t =  d  *  4 ==  g; t[1:0] =  b; end 3'd6, 3: begin t =	 1'b0; end default: begin t[1:0] <<= {6'(g <<  6), f[s3 +: 3]}; end endcase t += d; end endcase end else begin t |= (f ==  f) >=  32'd2892701111 >   t[3]; end end f1 = s3 ^~  33'sh1310af373 ===   c  ||  c[c[1:0]]; endfunction
  wire [15:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf1004_c0 u0 (.clk(clk), .x(!
a <<  9), .y(a ? 1'b1 :	 g), .v(v0), .z(z0));
  reg [15:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[g[10:8]][7:0] <= b; if (b) m1[g[10:8]][15:8] <= s3; end q1 <= m1[c[2:0]] + e; end
  wire [7:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf1004_c2 u2 (clk, & b, f ? f0(f, e) ? e != 
c :  k :  ~|6, z2, v2);
  always @(negedge clk) q3 <= ~| (d &&  d);
endmodule
