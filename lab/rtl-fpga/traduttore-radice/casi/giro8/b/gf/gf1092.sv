module gf1092_c3 #(parameter N = 7, parameter signed [5:0] K = 4) (input clk, input [3:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf1092(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output signed [0:0] q1, output reg [7:0] q2, output [11:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [3:0] x, input signed [7:0] y); reg [8:0] t; t = $unsigned(f) ||  (1'd1 ? s3 >=  a :  k[c +: 3]); t[7:3] =	 - g; f0 = & e; endfunction
  logic [69:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 3; else begin if ($signed($signed(c)) &&  k %  16) begin begin if (c > 	(h >  f) ? (f[11:9] &  // y + z
  PU) >>>  1 :  'h9a ? 2 :  h <<<  8) begin case (e[1:0] + 1) 4: begin r0 <= /* x */  d[4:4] ? {3{a}} :  (f[a +: 2] ==  a) <<  6; r0[35:19] <=  {8'(f
!=  f[12:12] -  'h1), 1'(+ (c !=  c[3:1])), g}; end 1: begin r0 <=
 e[d[7:5]]  >  /* x */ (~| f
      !=  a); end 1: begin r0[c[1:0] +: 1] <=  ! (e[4:1] ? s3 ? f :  2'sh3 :  {b, g}); r0[61:37] <=  ~&(f[d[2:0] +: 1] <<<  8); end default ; endcase r0 <=  $unsigned(a) <  ~^ f
+  a; end else begin r0[67] <=  f[a +: 4] !=  9'b100010100 ==  d; end end end end
  always @(posedge clk) q0 <= r0;
  wire signed [19:0] w1 = $signed($signed(h ~^  e));
  assign q1 = ~ s3;
  always @(negedge clk) q2 <= ^ w1;
  wire [3:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf1092_c3 #(.N(10), .K(-9)) u3 (clk, a ? (c[c[1:0]] ? 15 :
 b) ^  s3:  b, - ((f ~^  f[12:0]) *  w1[10:10]), z3, v3);
endmodule
