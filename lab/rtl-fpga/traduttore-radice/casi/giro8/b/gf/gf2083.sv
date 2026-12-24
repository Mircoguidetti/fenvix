module gf2083_c0 #(parameter N = 7, parameter signed [5:0] K = -4) (input clk, input [32:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf2083(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [10:0] q0, output reg signed [0:0] q1, output reg [63:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf2083_c0 u0 (.clk(clk), .x($unsigned(! a) <  {2'(c *  e)}), .y(b), .v(v0), .z(z0));
  reg [7:0] m1 [0:7]; always @(posedge clk) begin m1[g[10:8]][3:0] <= c; q1 <= m1[h[2:0]] + e; end
  logic [0:0] r2;
  always @(posedge clk) begin begin if (~& '0 ? (d[d[7:5]] |  g) ===  d :  d[4:0]) begin case (d[7:5]) default ; -2: begin begin r2 <=   s3[2:1] >>  0 <=  | a; r2 <=  ~& 19 <<<  (h[a +: 2] ~^  e) >>  6; end end 4: begin r2 <=  {g, 6'(7), 8'(g)} /* x */ < 
h <<<  6 ==  ~&
      (h >=  c); r2 <=  (k &&  {c, PS}) ==  $signed(s3 +  'h59d753f0); end 1: begin r2 <=  d[6:6] >>  2; casex (c) 4'b?1?0: begin r2 <= // y + z
   s3%  1 ^~ 
~^(g -  c); end 4'bx0??: begin r2 <=  PI ^ g <=  3'b11 -  /* x */ c; r2 <=   c; end default: begin r2 <=  signed'(f ~^  a) >  g; r2 <=  $signed(b  >  10) ^  ('h6b6c4a94 ^~  f !=  g); end endcase end endcase r2 <=  d; end else begin casez (c[1:0]) 2'b00: begin begin if (d) begin r2 <=  a -  a; r2 <= /* x */  20; end else begin r2 <=  g <  (d ===  e[c[2:0]]); r2 <=  a // y + z
  ^~  s3[2]; end end end 2'b??: begin begin if (16'b1011100000001001 <<  (c ^~  17)
* 	d) begin r2 <=   9'(d %  3'sd2 * 
      (k[30:27] >>>  g)); r2 <=  c
==  | 2 /  8; end else begin r2 <=  ! (k[a +: 4] ===  9'd415) ~^  (f[11:11] ~^  s3[1:1]); r2 <=  (k ^  d ~^  s3[1]) <  f[12:12]
      *  d; end end end default ; endcase casex (c) 4'b?111: begin r2 <=  d >>  2; end 3: begin begin if ({PS, 12'(3)} |  h[27:7] ||  g<<<  h &  /* x */ b) begin r2 <=
       + (b
^~  b) ||  {d[5:3]}; r2 <=  s3[1]; end else begin r2 <=  {4{f}} ? 'h6943aa4 :  (f[12:10] <  g[15:10]) /  3; end end r2 <=  12
      >>>  h &&  (c &&  {4{PU}}); end default ; endcase end end q2 <= r2 ^ d; end
  always @(negedge clk) q3 <= + c ^~  d[s3] <  h[15:6];
endmodule
