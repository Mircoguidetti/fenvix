module gf1063_c0 #(parameter N = 2, parameter signed [5:0] K = 2) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y - x;
endmodule
module gf1063(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [23:0] q0, output reg signed [63:0] q1, output [31:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input [2:0] y); reg signed [4:0] t; t = $unsigned(e ? y :  b /  4); begin if (e -  t[4:3] <<<  4 ? 4'(b) ? x ^~  g :  x :  g) begin t =  ^ 'h7 ~^ 
((k[29:24] |  18) /* x */ ^~  e !=  k); end end t =  (k || 	g) >=  s3; casex (s3) 3'b??0: begin begin if ((h[d[4:0]] ^~  s3) // y + z
  <<  0) begin case (c[1:0])  1: begin t[3] =  d &   9'(33'd4060998788); end endcase t |= (y[0:0] <<<  $unsigned(b)) %  7; end else begin begin t[1] =  1'd0  *  ((8'd133 <<<  1) -  y); t -= k <=  (PN <=  h !=  f); t[4:4] -= ^ PU; end end end end 3'bxx?: begin t =  (a ||  g) >= (c ||  a) ? unsigned'(a) :  | f  %  16; end default ; endcase if ($signed({g[a +: 2], 8'(x), h})) return (k /* x */ ^  (10 &&   a)) >=  x; return t; endfunction
  wire [3:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf1063_c0 u0 (.clk(clk), .x((d  ==  h[d[4:0]]) +  f + 
      (a >>>  4)), .y(a // y + z
  /  4), .v(v0), .z(z0));
  reg [3:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1[1] <=  ~ 16'd16700 /  1;
  always @(posedge clk) q1 <= r1;
  wire signed [19:0] w2 = (~& r1 ? 'h87 :  3) ^~  r1 <=   s3;
  assign q2 = $unsigned(c) +  b;
  bit signed [9:0] r3 = 1;
  always @(posedge clk) begin begin if (a) begin r3 <=  w2 ===  ~|
w2; end else begin r3[9:7] <=  k >  e; end end q3 <= r3 ; end
endmodule
