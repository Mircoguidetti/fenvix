module gf1185_c1 #(parameter N = 9, parameter signed [5:0] K = -10) (input clk, input [7:0] x, input [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = x % 5;
endmodule
module gf1185_c2 #(parameter N = 5, parameter signed [5:0] K = -3) (input clk, input signed [8:0] x, input [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x - K; assign v = K + y;
endmodule
module gf1185_c3 #(parameter N = 9, parameter signed [5:0] K = -1) (input clk, input signed [32:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf1185(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output [23:0] q1, output [35:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [7:0] x, input signed [2:0] y); reg [8:0] t; t = c /* x */ %   16; casex (d[7:5]) 3'bx0?: begin begin if ((t[1] ? {f, PU} :  k)	^~  h) begin t =  ! (c <  a); end end end 3'b110: begin t[7] =  ! k; t[8:5] =  g; end default: begin casez (d[7:5]) 3'b010: begin t =  h +  2'd0 >  (a <=  f) <=  (~& d[s3] // y + z
  |  d[7:0]); end 3'b???: begin begin if (a) begin t[3] =  & (d[6:6] ? x[4:4] :  b  %  4'sd5); t >>= $unsigned(PI
      >  k); end end end 3'd6: begin begin if ({PU} ^~  // y + z
  f) begin t =  (y ===  g *  x[7:5]) // y + z
  >=  $signed('h9a ^~  b); t ^= e ? t[s3 +: 4] <<  5 :  s3; end end begin if (h >=  16 ? (g ^~  9'sh1f8) ==  20'(x) :  8 & 
      (b ? g :  h)) begin t =  {k[32:32], e[7:7], c} ? h[22:13] &  20'(a) :  4'(s3); end end end 3'd0: begin t[6:5] =  b; begin if ((f ? a :  f) &  ({1{s3}} ||  t[1])) begin t >>>= (int'(y) ? 9'(k[8]) :  16'b1000110000001111) ^  (e[s3 +: 1] >>>  4) -  t[a +: 2]; end else begin t[c[1:0] +: 1] -= e >>  7 ~^  y >>>  9 &&  e[5:5] // y + z
  ^~  x; end end end default: begin t[3:3] <<= {b, PU}; t[0] >>= k |  /* x */ b /  7; end endcase end endcase casez (c[1:0]) 3'd6, 2: begin t[7] >>>= $unsigned(d[2] ? a // y + z
  ? g :  16'sh2c :  8'd174
? h // y + z
  :  a); end default: begin begin if (~^ $unsigned(c[1])) begin t =  f &  b ===  c[c[1:0]] ===  g[9:1]; t =  x; end else begin t[5:3] =  (h[26:23] ? g :  9'b100) ||  17; begin if (& k >=  (h[5:1] &&  e[s3 +: 2])) begin t[d[1:0] +: 1] <<<= (c ? k :  t) &&  s3 %  4 %  4; t[8:8] -= -
(! t) <<<  0; end else begin t[8:0] =  4'd3 >=  h !=  a; t[4:1] =  x <<<  f; end end end end t[7] =  a; end endcase f0 = f[9:8] ||  32'sh1acb3bd7 ===  (t ~^  // y + z
  b); endfunction
  function automatic signed [3:0] f1(input signed [7:0] x, input signed [2:0] y); reg signed [8:0] t; t = (17 ===  (y[1:1] ^  f[d[2:0] +: 1])) >>>  2; t =  h[27:27]; if (d) return c &&  x[d[2:0] +: 3] /* x */ ? {g[d[2:0] +: 1], a} :  g ^  // y + z
  {PU, PU}; return t; endfunction
  integer r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 1; else casez (d[7:5]) 4'd14, 3: begin begin if ((s3 ? PU
:  a) &  PI >>>  9) begin r0 <=	 & f0(d[c +: 2], d); r0 <=  $signed({4{2'(d)}}); end end end 3'b1?1: begin r0 <=  e; end 3'b101: begin r0[19] <=
 a; begin r0 <=  {b, f, c} ==  | (32'sh14e9236e %   1); begin if (g) begin r0 <=  ~^
      (c >  g); r0 <= // y + z
   g	-  a; end else begin r0 <=  {3{5'(f -  g *  '0)}}; end end r0[18] <=  (1'd0 ? e :  'h7e089ffd) |  $unsigned(g); end end endcase
  always @(posedge clk) q0 <= r0;
  wire [15:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1185_c1 #(27) u1 (clk, k, ($unsigned(d) ^  s3) ===  c, z1, v1);
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1185_c2 #(.K('ha4)) u2 (.clk(clk), .x((r0 ===  a) // y + z
  /  5), .y($signed(g)), .v(v2), .z(z2));
  wire [3:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf1185_c3 #(.K(16'd16313)) u3 (clk, g ||  s3, {1{4'((h >=  'h1f) <<  4)}}, z3, v3);
endmodule
