module gf2091_c2 #(parameter N = 6, parameter signed [5:0] K = -15) (input clk, input signed [8:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = x % 5;
endmodule
module gf2091(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [31:0] q1, output [11:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [7:0] x, input [2:0] y); reg signed [4:0] t; t = (c >=  g) +  e[4:1] ? k -  f[8:4]
:  (e >=  f) <<  6; begin if ((0 |  32'sh1e79b89f) <<<  e !=  (f[s3 +: 4] !=  2 /  4)) begin case (c) 5'd19, 0: begin t[4:3] =  g !=   t5'(e)	&  c[0:0] << (e[6:6] <<<  6); end 2: begin case (e[1:0] + 1) 1: begin t =  x[a +: 3] && 
(y[1:0] ? a :  {e}); t =  ~| ($signed(e[2:2]) ~^  /* x */ s3 /  4'sd5); end 1: begin t[4:0] ^= b; t =  e[7:2]; end 3: begin t[2:2] =  h[31:0] ? PI ^  f :  {h, b, s3}; end 0: begin t =  f /  5; t[4:0] =  x; end default: begin t[3:1] =  e; end endcase end 3: begin case (c) -3: begin t =  ~| (x && 
g); t >>>= t[4:1] && byte'(a ||  y); end default: begin t >>>= | t; t =  f<<<  b  |  d[6:0] +  t; end endcase case (s3) -3: begin t[4:3] =  (s3[1:0] /  2 &&  /* x */ $signed(x[7:7])) >>>  ($signed(k[s3 +: 2]) >>  7); end default: begin t[3:1] =  4'(c[c[1:0]] +  b)
&  {h, f[4:2]}; t =  'ha8; end endcase end 4'd14: begin begin if (11) begin t ^= x ? x /* x */ :  a |  y[2:2]; end else begin t =  k |  12; end end casex ({a, b}) 2'b1?: begin t[3:3] =  b; t =  (f[12:10] -  0 <=  /* x */ x) %  1; end -3: begin t =  g[7:3] <<<  6 && 
      $unsigned(d /  4); t[3:3] =  {d} ^~  (! e[7:7] &&  f); end 2'b1x: begin t =  t; end 2'd2: begin t =
 $unsigned(x ^  t) <=  // y + z
  {1{f}}; end default: begin t =  h[9] >>>  9 ? 6
:  20'(7); end endcase end endcase end end t &= t; f0 = $unsigned(s3); endfunction
  always @(negedge clk) q0 <= d;
  logic signed [15:0] r1;
  always @(posedge clk) begin r1 <=  $unsigned(d[4:1]); q1 <= r1 ; end
  wire [3:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf2091_c2 #(.N(1), .K(-4)) u2 (.clk(clk), .x(h[26] *  (k	>>  5 ==  a %  2)), .y(h), .v(v2), .z(z2));
  byte unsigned r3;
  always @(posedge clk) begin begin begin if (- (PU &&  e[6:4])) begin r3 <=  c; end else begin begin if (c[3] ^~  // y + z
  (~| s3 ? c[0] != 	b :  2)) begin r3[4:4] <=  12; r3 <=  k ^  (~ r1 ? s3 : /* x */  d ? b :  s3); end else begin r3 <=  (h[d[4:0]] ~^  7) -  6	^~  k; end end end end r3[7:1] <=  f; end q3 <= r3 + 1; end
endmodule
