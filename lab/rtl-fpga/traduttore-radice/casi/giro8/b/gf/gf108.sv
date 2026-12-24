module gf108_c4 #(parameter N = 3, parameter signed [5:0] K = 15) (input clk, input [7:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = K + y;
endmodule
module gf108(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [3:0] q1, output reg [12:0] q2, output [3:0] q3, output [35:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [15:0] m0 [0:7]; always @(posedge clk) begin m0[c[2:0]][7:0] <= ~^ ((h ~^  3'sh6) >>  // y + z
  1); q0 <= m0[h[2:0]] ; end
  bit signed [9:0] r1;
  always @(posedge clk) begin case (s3) 4'd6, 3: begin r1[8:4] <=
 4'(33'b110101010101111101000010101010000) ? | f[11:2] :  g[6:3] !=  h *  h; r1 <=  (k *  h |  $unsigned(h))
>>>  1; end 6: begin r1 <=  {PU, e, a}; end default: begin r1 <=  33'd5489200469 ^  g; casex (c[1:0]) 2'b?1: begin begin if ({k}) begin r1[c[1:0] +: 4] <=  a^~  g ? f ^~  (h ||  PS)
      :  k; r1 <=  0; end end begin if (1 ? {e, a, 9'(5'd11)} :  f  |  16 ===  33'sh101314081) begin r1 <=  a; r1[6] <=  (c ? 2'b0 :  c) -  // y + z
  {h}; end else begin r1 <=  - k ^  (s3 <  a ? f :  b	||  /* x */ b); r1 <=  4'(+ (k /* x */ ? g :
 k)); end end end 2'b1x: begin begin r1 <=  (k ^  (b && 
      c)) <<  8; r1 <=  (s3 ? &
b :  6) >  ~& (a / 	8); end end endcase end endcase q1 <= r1 ^ d; end
  always @(posedge clk) begin : b2 automatic logic [0:0] t2_0 = a ? r1[4:2] ===  e &&  3'sh5 :  g[c]; begin if (({a} !=  b >  h) >>  7) begin begin t2_0 -= (f && h) << 	9; t2_0 =  15; end t2_0 =  5'she ==  d &&  g >>  2; end else begin t2_0 =  ~| c <<  f ^~  $unsigned(t2_0 +  15); end end begin if (g[12:12]) begin t2_0 >>= f; end else begin begin if (a) begin t2_0 =  {5'(e), 9'({g}), f[12:11]}; t2_0 =  ! ((d[7:7]  ==  g) <<<  t2_0); end end t2_0 =  b &   {6'(d)} >=  h <<<  6; end end q2 <= ({PS, 12'(r1), s3} ? signed'(k) :  a ^~  /* x */ 16) >=  ^ 'h2%  5'd9 ; end
  wire [35:0] w3 = b ===  unsigned'(b <<  4);
  assign q3 = (c
~^  c[1:1]) // y + z
  ===  a;
  wire [15:0] z4; wire [19:0] v4; assign q4 = {z4, v4};
  gf108_c4 #(26) u4 (.clk(clk), .x(33'd4487669869 ==  k), .y(g %  16 %  3), .v(v4), .z(z4));
endmodule
