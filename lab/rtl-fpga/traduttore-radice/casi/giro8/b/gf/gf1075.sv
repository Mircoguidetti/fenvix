module gf1075_c2 #(parameter N = 1, parameter signed [5:0] K = 5) (input clk, input signed [8:0] x, input [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = ~y;
endmodule
module gf1075_c3 #(parameter N = 5, parameter signed [5:0] K = -13) (input clk, input signed [8:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y - x;
endmodule
module gf1075(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg [0:0] q1, output [6:0] q2, output [15:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [3:0] r0;
  always @(posedge clk) begin r0[3:1] <=  ! b !=  (g ^~  b) >>  9; q0 <= r0 ; end
  bit [5:0] r1 = 0;
  always @(posedge clk) begin begin if ((f ? 33'd850421499 :  12) <<  k[s3 +: 3] !=  ('0 ? r0[3:2] :  e[3:0])) begin casez (c[1:0]) default: begin begin if ({r0}) begin r1 <=  int'(g); end end end 2'b01: begin begin if (s3[0:0] ? ^ h + b	:  h[a +: 4]) begin r1 <=  signed'(g[15:3]); r1 <=  b >=  PI >  (r0 >=  5'b11011) ===  14 -  b
%  5; end else begin r1 <=  f; r1 <=  (b ===  c !=  f[c +: 4]) >>  3; end end begin if (^ h) begin r1 <=  c <  h; r1 <=  (k ^  (PI ^  b))	<=  b; end else begin r1[4] <=  r0; end end end -2: begin casez (e[1:0] + 1) 3: begin r1 <=  k; end default: begin r1 <=  $signed(e) <=  (r0 & 
      r0) ? 9'(32'sha54f903c / 	8) :  h; end endcase begin r1 <=  ((a ? a :  a) <<  3)
      %  8; r1 <= (e ? c ===  r0[2:0] :  c) ==  c[2:2] <<<  b; r1[1:0] <= +c %  1 >=  $unsigned(a); end end 2'b01: begin begin if (k + h) begin r1 <=  (r0 < g) <<<  s3; end end end 2'b1?: begin begin r1 <=  k[26:26] -  (a &&  11) ||  | (s3[1:1] -  b); r1 <=  4'(d[c +: 2] ? f >=  a :  & r0); r1 <=  s3 ? r0[2:1] >> 	a >>  r0  :  s3 *  /* x */ (f >=  f[d[2:0] +: 1]); end end endcase r1 <=  r0 <<  2; end end q1 <= r1 + 1; end
  wire [3:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf1075_c2 #(.N(8), .K(-6)) u2 (.clk(clk), .x(d[1:1] || 
k), .y((r0? g // y + z
  <<<  8 :  h	>  s3[2:2]) ? 1'd0 :  e-  g), .v(v2), .z(z2));
  wire [7:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf1075_c3 u3 (.clk(clk), .x(b ===  f &  s3 >=  20'(c)), .y(k), .v(v3), .z(z3));
endmodule
