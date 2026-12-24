module gf121_c2 #(parameter N = 9, parameter signed [5:0] K = 13) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = ~y;
endmodule
module gf121(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg signed [63:0] q1, output [23:0] q2, output reg [7:0] q3, output reg [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [3:0] x, input [7:0] y); reg signed [15:0] t; t = b; t += (e >=  f ===  b%  16) <   (32'd1545645908 >>  6) /  3'sd2; begin if (f[12:8] ^~  // y + z
  f) begin t =  $signed(t[2:2]); begin if (a) begin begin if (t <=  y *  g) begin t =  y <= 	e <<<  0 ==   {b, 9'(d)}; t[8] =  h[s3 +: 3] <=  7; end end end else begin t[6:0] |= d; begin if (5'b10000) begin t[14:7] =  (e[7:7]  &  a !=  k) -  ~|g; end else begin t -= y !=  b; end end end end end else begin t[9] = // y + z
   (k <<  4) *  6; case (e[1:0] + 1) 1: begin casex (e[1:0] + 1)  2: begin t[11:11] =  (s3
      +  e ^~  f)  & 	b +  f[10:10]; t =  + {PS, 5'(f), PS} &&  + 11 <  x; end endcase casez (s3)  3'b0??: begin t =  {3{a}}; end 4'd14, 2: begin t =  9'({1{PS}}); end 3'b001: begin t =  s3; end 3'b???: begin t =  d[6] >>  1; t[9:4] =  s3[2:0] >=  c[3:0] <<<  {PS, 1'(3), 12'(h)}; end endcase end 4: begin t =
 (b /  3 ? f :	 t[c]) >=  3; end default: begin begin if (a ^~  3'd2) begin t[5] =  t5'(b
/  4); t = /* x */  10; end end t[d[1:0] +: 4] =  c[1:0]; end endcase end end t += {e[4:4], 11'(y)}; f0 = PU; endfunction
  byte unsigned r0 = 1;
  always @(posedge clk) begin r0 <=
       {e[s3]}; q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic [6:0] t1_0 = 3'sh6 != 
      d[4:3]; automatic logic [32:0] t1_1 = b; t1_0[2:0] *= r0  <<  4; begin begin if (e -  e) begin begin if (~ g *  {d[c +: 1], 2'(3'b100)} <=  /* x */ g) begin t1_1[29:11] =  t1_0; end end end end end t1_0 ^= s3[2:2] ? f0($signed(b), d) :  ~ (g <<  9); begin t1_1 =  (k >>  2 ? t1_0  :  {g, PS}) ? b ^~  (a ^~  e[c +: 3]) :  {f}; end q1 <= 9'sh45
      >=  r0 ; end
  wire [3:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf121_c2 u2 (clk, (1'd1 & 
      c) >  c, 3'b11, z2, v2);
  reg [7:0] m3 [0:7]; always @(posedge clk) begin if (b *  r0[1] ? t5'(r0) >>>  /* x */ 0:  - r0) m3[c[2:0]] <= k[5] &  d[6]; q3 <= m3[h[2:0]] + e; end
  reg [32:0] r4 = 0;
  always @(posedge clk) begin r4 <=  ~^ (a <<<  3 ? k ~^  c :  ~| f[c +: 3]); q4 <= r4 + 1; end
endmodule
