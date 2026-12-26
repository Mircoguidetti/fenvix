//N
// giro8/b/gf/gf1105.sv gf1105
module gf1105_c0 #(parameter N = 1, parameter signed [5:0] K = -14) (input clk, input signed [32:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf1105_c2 #(parameter N = 1, parameter signed [5:0] K = 10) (input clk, input [3:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y - x;
endmodule
module gf1105_c3 #(parameter N = 6, parameter signed [5:0] K = -4) (input clk, input [32:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y >>> 1;
endmodule
module case_1622000007(input clk, input rst, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [11:0] q0, output [32:0] q1, output [23:0] q2, output [23:0] q3); wire rst_n = ~rst;
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [10:0] x, input signed [2:0] y); reg signed [8:0] t; t = (0 !=  y ~^   h !=  1'sh0) /  4'sd5; t >>= ~& (e ~^  14); t =  (y <  k
      <=  
  x >>>  a) <<<  0; begin if (& (| x ==  g[a +: 1])) begin casez (c[1:0]) 2'b01: begin t =  x[8]; end 2'b?0: begin begin if (s3) begin t =  h; end else begin t =  ~^ ((b |  k) ===  t); t |= e; end end t[3] =  PU ^  f; end 2'b11: begin t =  f; begin t =  b >>  5; t[7:2] =  f; t <<<= byte'(| h[4] ? b :  s3 %  5'd9); end end default: begin begin if (d !=  f) begin t >>= t ? 4 &&  s3 : $signed(+ s3); t[8:8] =  g >=  t ^~  b; end else begin t[3] =  k ===  t |  {6'(t <<<  9), PU}; t >>>= {2{PU}}; end end t[8:8] =  (s3 ? g :  a) %  1; end endcase end else begin begin if ((b != 	PN ? y -  a 
  :  {y, t, b}) &&  x &  (b ? c :  a)) begin t[3] =  g[13:10] >>>  
  2 < (b ^  f) ? s3[1:0] : byte'(g); end end begin if (& $unsigned(h >>  s3[1:0])) begin t[0:0] =  f; t <<<= f[7] +  (x +  & a); end end end end f0 = d ? ^ f[s3 +: 3] ||  e[6] == 
c  :  y; endfunction
  function automatic signed [7:0] f1(input [3:0] x, input [7:0] y); reg [4:0] t; t = (9'd290 ? e >  a :  h) ^~  (y !=  a) 
  <<  7; t -= t; if (13 + 
      $signed(4'b1100) *  (y ==  e[7:6])) return $signed(x)	>  k ^  s3; return t; endfunction
  wire [3:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf1105_c0 #(5) u0 (clk, k ^~  c, k, z0, v0);
  wire signed [35:0] w1 = h	~^ !  (32'b100110011110111001010111011110 <  e);
  assign q1 = s3 !=  a;
  wire [3:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1105_c2 u2 (clk, b &&  a, e - 
a <<  ^ /* x */ (f[12:12] +  d), z2, v2);
  wire [3:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf1105_c3 #(.K(5'd22)) u3 (.clk(clk), .x($unsigned({a, 5'('h0 ||  g)})), .y($unsigned(w1)), .v(v3), .z(z3));
endmodule

