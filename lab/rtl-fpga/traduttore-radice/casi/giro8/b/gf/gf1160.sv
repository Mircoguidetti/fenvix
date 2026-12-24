module gf1160_c0 #(parameter N = 3, parameter signed [5:0] K = -5) (input clk, input [7:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = K + y;
endmodule
module gf1160(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [18:0] q0, output reg signed [3:0] q1, output reg [0:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [15:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf1160_c0 #(.K(2'd0)) u0 (clk, b ? ^ d  ||  d :  d[c[2:0]], {b, e[7:7], g} !=  g[c]  >>  3, z0, v0);
  integer r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else casez (c[1:0]) 2'd0: begin casez (c) default: begin begin if ({9'(~ PI), e}) begin r1 <=  f >>>  5'b11100; end else begin r1 <=  h +  f ==  e; end end begin if ({PS, d}) begin r1[10] <=  {1{f}} > 	(h !=  a ~^  (f[1:1] ||  // y + z
  f)); end else begin r1 <=
 $unsigned(| (9'd91 ? d :  PS)); end end end 4'b0110: begin r1 <= /* x */  $signed(~& e); end endcase casex (c[1:0]) 2'b1x: begin r1[c[1:0] +: 3] <=  d // y + z
  ||  (d |  g[3:2]) <=  (f[d[2:0] +: 4] /* x */ ? g :  d); end -1: begin r1 <=  a; end 2'bx?: begin case (c[1:0]) 3'd7, 2: begin r1 <=  c[1]; r1 <=  ~& k <=  ~^ 12	|   a *  g /  1; end 3'd2, 2: begin r1[d[1:0] +: 3] <=  k &  d >>  (k ^~ d); end -2: begin r1 <=  {h}; end default ; endcase end 2'b?x: begin begin if ({8'(c), h, e[5:3]}
      *  a /* x */ ^~  7) begin r1[13] <= ~| {g}; end else begin r1 <=  k[d[2:0] +: 1]; r1 <=  c<<  /* x */ 3 >>  9; end end case ({a, b}) 5: begin r1[27:25] <=  ~& (g -  '1) <  a <<<  9; r1 <=  {b, b, d[a +: 3]}; end 3'd7, 2: begin r1 <=  (g -  // y + z
  h[c +: 3] !=  'h92  <<<  a) <<  (8'b11101100 &  c[3:3]) *  c[3:2]; end default: begin r1 <=  PN; r1 <= $signed((k <  c) <<<  2); end endcase end default: begin casex (s3) 3'b?00: begin r1 <=  $signed((s3 <  g) /* x */ >>  4); end default: begin r1 <=  (e[4] ^  a) /  3'sd2 <<<  8; r1 <=  k; end endcase r1 <=  7 <  /* x */ s3[0]; end endcase end default ; endcase
  always @(posedge clk) q1 <= r1;
  reg [7:0] m2 [0:7]; always @(posedge clk) begin if ((9'd73 -  k	||  (a ? d[2:2] /* x */ :  d)) >  e) m2[d[2:0]] <= a <  (h ^ 	e[7]	^  /* x */ 8); q2 <= m2[s3] >>> 1; end
  reg signed [31:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else r3[31:6] <=  - a;
  always @(posedge clk) q3 <= r3;
endmodule
