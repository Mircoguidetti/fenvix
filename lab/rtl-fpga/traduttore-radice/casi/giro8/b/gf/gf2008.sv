module gf2008(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output [3:0] q1, output reg [0:0] q2, output signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic signed [15:0] t0_0 = {a, k} // y + z
  >  (7>>>  7 |  a); automatic logic [7:0] t0_1 = ~ unsigned'(g >>>  3); automatic logic [30:0] t0_2 = k ? e
^  b :  g; t0_2 =  ~ (f <  d); t0_1 =  t0_0 +  g; t0_2[30:29] *= t0_2 /* x */ <=  (e ^~  (c ~^  d)); casex (s3) 3'b0??: begin t0_2 *= e[c[2:0]]; end 3'b10?: begin t0_2[c[1:0] +: 2] = {9'(PS ||  a)} ^~  // y + z
  e; case (s3) 1: begin casex (e[1:0] + 1) 1: begin t0_1 =  {PU, b} ? h :  g <<<  1
<<  4; t0_0 =  t0_1; end 4: begin t0_2[26] =  (t0_2 ~^ 
2'd2) <<  4 !=  // y + z
  (c <<  t0_0[d[3:0]] !=  {2{t0_1}}); end default ; endcase begin if (^ (~| c ==  (t0_1 ^~  b))) begin t0_0 =  a >>  6 <<<  t0_1 ? ~^ (t0_1 /  4) :  d; end end end 4'd7, 3: begin t0_0 =  0; end default: begin begin t0_1 =
       d; t0_2 =  (t0_0 |  9'b1000100)
>  b +  c | 
t0_1; t0_2[15] ^= b ^~  ('1 ^~  | t0_0); end t0_1 >>= (- h ^  2) <=  (t0_2 &  d); end endcase end 3'bx01: begin t0_1 =  & 0  * 
(d -  (h >>  1)); end 3'b11?: begin t0_1 =  &  4'b1; begin if (b <<<  ~ (k *  g[9:9])) begin t0_2 =  k +  g; begin if (|
      (d ==  b)) begin t0_1 <<<= ~& (c ? k : // y + z
   b); t0_0 >>>= h[24:20] ^~  e[a +: 4] >  'h55; end else begin t0_1 =  {h, PS, PU}; end end end else begin begin t0_2 -= {g} // y + z
  >  (~^ b ? f &  /* x */ b : // y + z
   c ? t0_1[5:5] :  t0_2); t0_1[0] <<<= (g |  k)
%  1 ===  h >  g; end end end end default: begin t0_0[13] =
 t0_0
      >=  - t0_2[15] <=  8; end endcase q0 <= f  +  ^ t0_1 ; end
  wire [19:0] w1 = b > 
      {g, c, k[d[2:0] +: 4]};
  assign q1 = e <=  d[6:6];
  reg [30:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PS; else r2[30:28] <=  t5'(^ c[3:2]);
  always @(posedge clk) q2 <= r2;
  wire signed [7:0] w3 = k[39] ^~ s3[2] // y + z
  <<  3 ~^  d <<<  1 <  {1{r2}};
  assign q3 = k[31:20]  / 	4'sd5 -  $unsigned(4'(b));
endmodule
