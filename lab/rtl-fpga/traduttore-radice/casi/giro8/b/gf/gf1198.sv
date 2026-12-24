module gf1198(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [3:0] q1, output reg [0:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [3:0] x, input signed [7:0] y); reg [8:0] t; t = e[7:5] ^   18 ^  e *  // y + z
  {4'(h), f, b}; t =  ^ 10 - 
{b}; begin if ((f && b)  ===  (y | 
      'h7 >>  b)) begin t -= (f -  g[d[3:0]] ? b :   k) /  /* x */ 3'sd2; t -= 4'(t ? 2'd0 :  y[1:0] *  e[0]); end end f0 = e[7:3] ^ 
3; endfunction
  always @(posedge clk) begin : b0 automatic logic [32:0] t0_0 = (b ^~  e <<<  9) >= 
      (h[15:12] >  d); automatic logic [69:0] t0_1 = & (32'b100011011111011111110101011000 && b) ~^  g ==  b; automatic logic signed [0:0] t0_2 = (k ? g :  a) *   4'(a) >=  (d /* x */ <  b ? d[d[2:0] +: 3] :  g <=  b); t0_2 = a; t0_0 =  e[c[2:0]]; casez ({a, b}) 2'b?1: begin begin if ($signed(t0_2) &  e[7:4]) begin t0_2 ^= s3 / 4 <<   8; t0_2 -= h <  a; end else begin case (e[1:0] + 1) default: begin t0_1 =  t0_2 <<<  5; t0_1[38:27] =  f[s3 +: 2] /  16; end 4: begin t0_0 &= f; t0_1 =  2'b1; end 3: begin t0_0[30] = (c >=  a) +  f0(h[31:30] ^~  t0_2, e); end 2: begin t0_0 =  ~ $unsigned(k)
      &&  (4'sh6 <=  t0_2 ? d <  f[12:0]:  8'd199 *  f); t0_2 =  5; end 4: begin t0_0[31] =  t0_2; end endcase begin if (t0_1 &&  f) begin t0_2 =   ^ (s3[1:1] // y + z
  ? a : /* x */  s3); end else begin t0_2 ^= t5'(e[d[2:0] +: 4]); t0_0 >>>= b; end end end end case (d[7:5]) -2: begin t0_0 =  $unsigned(a); end 4'd7, 0: begin casex (s3) 3'd3: begin t0_1[67:61] =  a ==  d; end 3'b?0?: begin t0_1 >>>= - $unsigned(b); t0_1 =  g[9] &  b *  PS >=  ('h6	<=  g); end 3'b?1?: begin t0_2 =  (g[13:12] |  g) ==  // y + z
  e >>>  8 &  g +  c; t0_2 -= c ===  (signed'(t0_0)	!=  e); end 3'b100: begin t0_0 =  (g ^  t0_1) >  s3 !=  k; t0_0 += d ==  h[29:25] /* x */ &&  t0_1[a +: 3] &&  f0(c[3:2] <=  b, s3); end default ; endcase end default: begin t0_2 =  s3[2:1]; t0_0 |= $signed(c) - 
      t0_0 ^  {PU}; end endcase end 2'b00: begin case ({a, b}) -1: begin casez ({a, b}) 2'b0?: begin t0_2 =  ~|	(c ^~  s3) |  h[6] <<  & f; end 2'b0?: begin t0_1[26:20] -= | (t0_0 <<<  b // y + z
  &  (t0_1[d[2:0] +: 1] ? k :
 d)); t0_2 =  (g ? c : t0_2) /* x */ <<  4; end endcase end 7: begin t0_1 =  | ((14 /* x */ ? 'h117d0d48 :  t0_1) |  t0_1[69:56]); t0_0 ^= PU /* x */ >=  g; end -2: begin t0_2 |= t0_2 &  d; begin if (b +  (g /* x */ ||  s3) !=  h) begin t0_2 =  b <<< 	6; t0_1[d[1:0] +: 2] |= b >>  $signed(b) <<<  // y + z
  1'sh1; end else begin t0_0 = 'h5b3653f6; t0_1 =  f0(b ? ^
g :  t0_1[36], k); end end end endcase begin if ('0) begin case (s3) 4'd10, 0: begin t0_1[51:41] |= g <<<  0; end endcase end end end default: begin t0_0 -= | (t0_1 /* x */ <<<  t0_2); end endcase q0 <= !
      (t0_0 <<  3) ; end
  logic [2:0] r1 = 1;
  always @(posedge clk) begin r1[0] <=  '0 ^  k[27:14]; q1 <= r1 ; end
  logic signed [7:0] w2; always_comb begin w2 = s3 <  {PS, r1}; w2 =  7 /  8; end
  always @(posedge clk) q2 <= w2;
  always @(negedge clk) q3 <= $unsigned(k[29:29]);
endmodule
