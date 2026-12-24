module gf2069(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [31:0] q1, output reg [3:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic signed [32:0] t0_0 = ((32'b1001111011001011111100010110100 ==  f) >>  3) +  (a ^  (h ^  a)); automatic logic [47:0] t0_1 = d; begin if (c
      /  4'sd5) begin t0_0 =   (e ==  b ~^  /* x */ k) >  d[4:4]; end else begin casez (s3) 2: begin begin if (~| '0 -  (d[6:2] || 
      (1 ? s3[2:2] :  a))) begin t0_1 <<<= 6 ~^  d; t0_1[28] =  + h; end else begin t0_0 >>= a ^~  b; t0_0[32] =  {2'(a), f}; end end end 3'b??0: begin casez (d[7:5]) 3'b110: begin t0_1[41:37] =
       {11'(b >= (e ? s3 :  14))}; end 2: begin t0_1 =  $unsigned('h8a); t0_1[33:22] =  (c ===  (e ^  a)) <<<  $unsigned(d[s3 +: 4]); end 3'b1?1: begin t0_0 =  b; t0_1 >>= (e !=  a &  k[a +: 1]) !=  (t0_1 !=  (e // y + z
  ? e  :  b)); end 3'b001: begin t0_1 =  +
      g[14:9] >  c[0]; t0_1 += ~| s3; end default: begin t0_1 = ~^ ((k +  g)
%  /* x */ 1); end endcase begin if (t0_1 ? ~& $unsigned(h) :  a) begin t0_1[d[1:0] +: 1] =  e[4]; t0_0 -= a <<<   (e >=  8'd114 ==  e); end else begin t0_1 =  & d; t0_0[25:25] >>>= c ||  h; end end end 3'b?10: begin case (c[1:0]) default: begin t0_1 &= s3 >>  4; t0_1 =  d[6:6]; end 2'd2: begin t0_0 &= e >>  (f[c +: 2] !=  h) >>  6; t0_1 =  - (b ||  5'sh18) /* x */ +  s3; end 3'd7, 3: begin t0_1[4] =  h[d[2:0] +: 1] > 	d; end endcase t0_0 -= h %  4; end default: begin t0_0 =  h; begin if (a >  k >>   9 ^~  /* x */ ~& (+ f)) begin t0_0 =  $unsigned(20) ==  c[0:0] %  5 -  (33'b11111011010001111001110110001100 -  4'sh5); end else begin t0_0 =
       s3 ^~  d; t0_1[d[1:0] +: 1] =  t0_1[s3 +: 4] ==  t0_1; end end end endcase t0_1[46:36] =  t0_1; end end t0_1 =  f; t0_1[c[1:0] +: 4] =  (h ===  h +  k[c +: 1]) <  (s3 ? a ? t0_1 :  s3 :  {b, 6'(a)}); t0_0 =  {e, t0_0, t0_0}; q0 <= ~| ('h3 ~^  t0_0
/  3'sd2) ; end
  always @(posedge clk) begin : b1 automatic logic [47:0] t1_0 = {1{9'($signed(c[3:3]))}}; automatic logic [2:0] t1_1 = k[a +: 2]; automatic integer t1_2 = f[12:10] &&  g /  // y + z
  3; begin t1_1 <<<= g; t1_1[1] =  a ||  b; end begin casez (s3) 3'b100: begin begin t1_0 =  h  &&  (b <=  f[9]) >>>  7; t1_1 =  t1_1 ? c /  // y + z
  4'sd5 :  t1_2 /  1; t1_1[1:1] = /* x */  ~ b; end t1_0 =  c /  7; end default: begin t1_0[c[1:0] +: 1] =  b; end endcase end t1_0 =  13 >  & 7; q1 <= {k, 8'(d), 8'(s3)} <=  t1_1[0:0] ; end
  logic [15:0] w2; always @(*) begin w2 = $unsigned(PN); w2 = // y + z
   (e ? s3 |  g :  a) === 	a; end
  always @(posedge clk) q2 <= w2;
  always @(negedge clk) q3 <= (d ^  d[4] !=  w2) *  (s3 +  b);
endmodule
