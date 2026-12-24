module gf1095(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [63:0] q1, output reg signed [3:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic byte t0_0 = f[d[2:0] +: 2]<=  h[30:30] // y + z
  ^~ 
a; begin if ((s3[2:0] !=  h <  c[3:0]) <=  t0_0 >>>  8) begin t0_0 = e[7:0] >>>  0 ? 20'(a |  f) :  - d ^~  k[10]; t0_0 =  d ? 17 !=  a :  t0_0; end end t0_0 = /* x */  h[g[4:0]]; t0_0 =  g; t0_0[1:1] =  ~| (t0_0 ~^  /* x */ e[5:2]); q0 <= 9'(s3) ; end
  always @(posedge clk) begin : b1 automatic logic [15:0] t1_0 = 9'b101000011 ||  | k; t1_0 += t1_0[10]; begin if (h <<<  7) begin casez (c) 4'b10?1: begin t1_0 *= 16; end 4'b0101: begin t1_0[7] ^= c -  s3[1:1] >=  e; end 4'b10??: begin begin if ($unsigned(b) *  f) begin t1_0 =  b; t1_0 = // y + z
   (10 ? {g[d[3:0]]} : b +  'h0) ^  (f // y + z
  | g); end end t1_0 =  {PS} ? s3[2:2] :  k |  a; end default ; endcase t1_0 <<= {a}; end end t1_0 =  (2'b11 |  a) >= 
(f ||  3'sh4); case (c) -3: begin begin t1_0 =  ^ 4; begin if (int'(~ PU >>>  6)) begin t1_0[13:10] -= {g, a}; t1_0 += 20'(s3[1] >>  b); end end end begin if (d[c[2:0]]) begin case (s3) default ; 1: begin t1_0 |= 0; end 4'd13, 1: begin t1_0 =  e; end -3: begin t1_0 &= e <<<  2; t1_0[8:1] =  $signed($signed(g)) &  (h %  5'd9 ||  (e ||  a)); end -2: begin t1_0 =  g; t1_0 =  g[2:0] ^~  k[27:21]; end endcase begin if (g) begin t1_0 <<= e <<<  4; t1_0 =  f &  & (a
-  // y + z
  h); end end end else begin t1_0[12] =  -	(a ? a :  16'shc991) <=  d
+  16'b1010111001101010; end end end default: begin begin if ($unsigned(c)) begin begin if (~ k) begin t1_0 += ^ (h *  t1_0) // y + z
  *  t1_0; t1_0[d[1:0] +: 2] =  a >=  ((k |  1) >=  e); end else begin t1_0 =  {4{d}}; end end end end t1_0 <<<= t1_0 >   !
      (f ===  f); end endcase q1 <= c[c[1:0]] ; end
  logic [6:0] w2; always_comb begin w2 = ({2{f}} ? c[3:3] ==  e :  a) ? - // y + z
  {h, e[5:0]} :  h; begin if (d *  c %  2) begin begin w2 >>>= g; end end end w2 += byte'(c ? g[c] :  c)	==  g[s3 +: 2]; end
  always @(posedge clk) q2 <= w2;
  logic [31:0] r3;
  always @(posedge clk) begin begin r3[22:21] <=  8'shf3 >=  | d[d[7:5]]; end q3 <= r3 + 1; end
endmodule
