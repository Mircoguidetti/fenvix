module gf2007_c2 #(parameter N = 1, parameter signed [5:0] K = -6) (input clk, input [8:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = ~y;
endmodule
module gf2007(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [32:0] q0, output reg [31:0] q1, output [18:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [10:0] x, input signed [7:0] y); reg [15:0] t; t = (e ? t
      <  k :  20) ? s3 ^~ 	g :   ~| b; t =  9 !=  // y + z
  x; t ^= e |  ({PS, 6'(k[39:0]), 8'(d[7:7])} ? g :  5'shf >>  2); begin if ((a >  h[5] <  f) %  16) begin t &= (g  ~^  1'sh1) >>  ^ (f && 
a); t =  a >>  g <<<  2 >=   1 <<  1; end end f0 = f[d[2:0] +: 2] != (y /* x */ !=  a); endfunction
  wire signed [35:0] w0 = ~^ // y + z
  d;
  assign q0 = ((s3 == 
      a) <<<  int'(g)) +  ((d ? f :   s3) <  a);
  always @(posedge clk) begin : b1 automatic logic [32:0] t1_0 = - d; automatic byte unsigned t1_1 = 9'(h -  g); begin if ({g}) begin case (s3) 4'd7, 3: begin case (s3) 1: begin t1_1[4:4] -= b; t1_1 -= ~ 5'd17 -  $unsigned(e !=  h); end 1: begin t1_0[d[1:0] +: 4] ^= - t1_1[5:5] > 
~& 32'b111101001001011111001000001110; end endcase end 3'd6: begin begin if (- (w0 ? ~^ e[4:4] :  15)) begin t1_1[7:6] =   (~^  w0
? d :  t1_1 >=   h) & 	'1; t1_1 &= d[6:1]  &&  b; end end end -1: begin begin if (- k ? s3[1:1] :  byte'(! /* x */ h)) begin t1_0 =  'h2a64003c <<  7; end end case (c[1:0]) -3: begin t1_1[5:5] ^= 9'sh1f6
? e[7:3] &  2 :  $unsigned(f[a +: 2] <<  6); t1_1[5:5] =  s3 ^  t1_0[22:22] <<<  (b <=  '0); end default: begin t1_1[d[1:0] +: 4] =  c; t1_0[29:2] =  g ==  3'd4 ? 20 ^~  19 :  'h4 // y + z
  +  (w0 /* x */ &  c); end endcase end 4'd11, 0: begin t1_1 =  (t1_0[17:15] ==  /* x */ h) %  7 >>>  4; end default: begin begin if (8'd250 !=  h) begin t1_0 *= b; t1_1 += w0 ? a :  2'sh1
      ==  b ? c &  t1_0 :  t1_1[3] ~^  h; end end t1_0[25] =  s3 +  + d[4:2]; end endcase end else begin t1_0 =  {4{c}} <  c; end end t1_0 >>= d; q1 <= {11'((d[4] >>  h) / 	4), s3, g} ; end
  wire [15:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf2007_c2 #(.N(12), .K(-6)) u2 (clk, d[5:2] *  33'sha9eff758 ~^  (18 ? a :  f0(k[a +: 3], h[a +: 1])), $signed(b), z2, v2);
  integer r3 = 0;
  always @(posedge clk) begin begin r3[24:8] <=  s3 !=  (k !=  f0(a, e)); end q3 <= r3 + 1; end
endmodule
