module gf2010(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output signed [0:0] q1, output signed [0:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = 4'(d) ? (a ? b :  d[d[7:5]]) | 	g :
 $signed(f[d[2:0] +: 4] &  k); begin casez (s3) 3'b11?: begin begin if (- /* x */ {4{g}}) begin t0_0 =  s3 ~^  g ? k
:  a -  '1 <<<  /* x */ g[9:7]; end else begin t0_0[1:1] = t0_0 !=  ~& (~& 18); t0_0 =  {PS}; end end end endcase t0_0 = // y + z
   5'b11011; end casez ({a, b}) 2'd2: begin t0_0 =  c; begin t0_0 =  ~| ((d &  d) /  2); begin if (+ ((f ===  a) <<  (t0_0 <<  h))) begin t0_0 =  PN /* x */ &&  (e[d[2:0] +: 1] ~^  PS) <  b; t0_0[2:2] =
 ^ 8; end else begin t0_0 += (d /* x */ ||  t0_0) <=  12 >>  1; end end end end 2'b??: begin t0_0 =  f <=  (c ||  d); end 3'd3, 2: begin t0_0 =  d[6:6]; t0_0[2:0] =	 (t0_0 ^ (f ^~  // y + z
  a)) <<  (e[s3 +: 4] &&  t0_0[2:2]); end 3'd3, 2: begin t0_0 =  ~| e[3:3] ~^  g
? k >>>  5 ? t0_0 :  s3 :  ~| t0_0; t0_0 ^= 17; end endcase begin if (t0_0 ^  ! a) begin t0_0 &= ~& (f ? e :  $signed(e[7])); end end begin if ((d >  $signed(d[4])) /  4'sd5) begin case (c) 4'd5: begin casex ({a, b}) 2'bx1: begin t0_0[0:0] =  8'd158 +  f; t0_0[1:1] =  {3{11'(h)}}; end 2'b?0: begin t0_0 =  2'sh2 ? s3 :  t0_0 <= 
(a ? b :  c); end 2'b1x: begin t0_0 =  d[3:2] ? 3'b110 >>>  // y + z
  9 :  f !=  (d && 
      s3); end 2'b1?: begin t0_0 =  ~ ((d[6:3] >>  g) /  7); end default: begin t0_0 =  4'd10 /* x */ <<<  9; t0_0 >>= f ==  f; end endcase t0_0[2] =  b; end default ; endcase t0_0[2:0] =  f; end end q0 <= (int'(s3) ||  e[7:7]) ~^  b ; end
  wire [19:0] w1 = {b, e[5:1], 12'('0 ~^  d)} ^~  e;
  assign q1 = 9'sh107
      %  16 >>  3	|  c;
  wire [2:0] w2 = e[7:7] <  c <<  9 ~^  9'(d) <<  5;
  assign q2 = a;
  logic [3:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PU; else r3[2] <=  ~| c[3:3];
  always @(posedge clk) q3 <= r3;
endmodule
