module gf1088(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [31:0] q0, output reg signed [3:0] q1, output reg signed [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [35:0] w0 = 5'sh13;
  assign q0 = e >  {6'(k[15] &  b)};
  always @(posedge clk) begin : b1 automatic logic [7:0] t1_0 = h; automatic logic [69:0] t1_1 = c; begin if (((8'sh20 <<<  'h4fbcbdd9) +  a) %  16) begin begin if (k) begin begin if ((b !=  b) -  a) begin t1_0 <<<= h ? c :  c; t1_0 |= 2'b11; end else begin t1_1[c[1:0] +: 2] ^= (33'she1370925 |  s3) === w0[a +: 3] <<  2 <  (w0 == 
w0); end end t1_1 =  f; end else begin begin if (s3 /  5'd9) begin t1_0 >>>= 'h2b7754bc &  + c; t1_0 =  (d <=  k) +  (t1_0 ==  (f ? b :  k[23:5])); end else begin t1_1 =  ~& (| s3 ? k :  s3	? h[g[4:0]] :	 a); t1_1[d[1:0] +: 2] =  c >>>  c[1:1]; end end end end t1_1 >>= (d[7:6] &&  c)
<<  3; end else begin t1_0[d[1:0] +: 4] ^= f &  2'd3; t1_1[23:23] =  ~ t1_1 /* x */ &  // y + z
  (~^ 3 ? s3 :  f); end end t1_1 >>= 9'b1000011 >> 
(t1_0 &  3'd3) ===  (f &  a); t1_0 =  t1_1; begin if (g /  4) begin t1_0[4:3] >>= h >= 	(- s3 ^  w0); begin if (t1_1) begin t1_1[58:56] =
       w0[26:10] /  7 ==  // y + z
  - e[6:6]; t1_0[7:7] =  ~ ((b &&  s3) >>  5); end end end else begin t1_1 ^= 32'b10100010100010000000110111111111 +  k[29:29]; casez ({a, b}) 2'b00: begin begin t1_1[47:6] =
       ^ f
!=  g &  (4'b100
&  h); end casex (s3) 5: begin t1_0 =  (a // y + z
  ===  t1_0) %  /* x */ 5'd9; t1_0 *= (d /* x */ <  w0 &&  c) >> 	(a
<<<  9 &  (k |  g)); end 3'd7: begin t1_0[2] =  ({h[s3 +: 4], a} <<< 
8) %  2; t1_1 =  ~^ s3[0:0] ==  (t1_1<  s3[2]
      &  s3 >>  7); end 3'b11?: begin t1_1 =  s3 -  t1_1; end default ; endcase end 2'd1: begin casez (c[1:0]) 6: begin t1_0 =  h; t1_1 =  $signed(h); end -1: begin t1_0[7:7] -= t1_1[s3 +: 1]; end default ; endcase end -3: begin t1_0 =  b +  (k &&  w0) ? a :  h &  (a ^ 	d); t1_0 |= ! ((5'b1 >=  /* x */ f) %  3); end 2'b??: begin t1_1[11] =  & g <<<  b; t1_1 =  k /  16 >=  (g ~^  c[0] ^~  t5'(18)); end default ; endcase end end q1 <= t1_1 >  ((b
||  d) <=  ~| 'h2ffda5cd) ; end
  always @(posedge clk) begin : b2 automatic logic signed [30:0] t2_0 = c <= 
      $unsigned(PS) <= 1'b1
      >>>  9; automatic logic signed [2:0] t2_1 = {f[11:4]} ? k :  s3 ==  e; t2_0 =  h[a +: 1] >>  0; t2_0[10:8] =  {t2_1[2], PS, 11'(d ? {e} :  t2_1)}; q2 <= s3 ^  g >=  PI // y + z
  ||  1'd0 ; end
  reg [47:0] r3;
  always @(posedge clk) begin r3[46:12] <=  w0[34] !=  k; q3 <= r3 ; end
endmodule
