module gf1199(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [32:0] q1, output reg signed [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [3:0] x, input signed [2:0] y); reg [15:0] t; t = s3[2:1] // y + z
  ===   (g ? t ===  g[d[3:0]] :
       s3); begin t =  ^ (~| (g[12] |  k)); t[1] =  3 <<<  7; end begin t <<= x ^  (t <  a ? k[16:4] /  2 :  $signed(a)); t =  t5'(4'(x)); casez ({a, b}) 3'd1, 2: begin t[6:3] =  $signed(15); t[15:9] >>>= {x} ||  (c /* x */ ? x :  b); end 2'b0?: begin begin if ((f ||  d) ~^  y) begin t =  y
>=  (int'(g) ? h :  b ? k :  k); t[c[1:0] +: 1] =  e ? d :   | (16'd26280 <=  e); end else begin t[5:1] <<<= 9'($signed(PS) ^  // y + z
  d); t[10] |= (16 *  g[c] ==  g) >=  | f[10:0]; end end end 1: begin begin if ({d[d[7:5]], 7'(f[10:10]&  (d[6:4] &  y)), s3}) begin t[6:5] =	 y; t *= k[s3 +: 2] <<<  a	-  e&  & /* x */ k; end else begin t =  (('h2b3ada20	|  f) ^  t) /* x */ -  e; end end t =  | c; end 2'b?1: begin t[15:15] *= {g}; begin t -= f ^  b ^~  s3[2:0]; end end default: begin begin t =  a ===  $unsigned(t >  c); t >>= (s3 <<<  9) /  8 ==  c; t[8] =  (y <<  k ? e[6:4] <=  f :  b // y + z
  ? t :  x) ~^  - (8'd74*  13); end t[d[1:0] +: 4] =  8'she8; end endcase end if ($signed(c) <<  4) return $unsigned(c[1]); return t; endfunction
  logic [30:0] r0;
  always @(posedge clk) begin casex (d[7:5]) 3'b1x?: begin case ({a, b}) 3'd3, 2: begin r0[7:6] <=  14 >=  PU  <  signed'(d); end 3'd1, 1: begin case (d[7:5]) 2: begin r0 <=  (a >>  k[d[2:0] +: 3] ? 32'b10010010110111110010001001101000 :  s3) <<<  8; r0 <=  9'b110111 <<  6; end 3: begin r0 <=  e[4:1] >  (b // y + z
  <  k) |  d; r0[c[1:0] +: 4] <=  e; end 4'd9, 2: begin r0 <=  {k}; r0 <=
       c <<  0 ===  (k[33:12] ==  k); end default: begin r0 <=  g[c +: 1] >>>  7 >=  b ? {d} :
 $signed(e[5:5]); r0[17:14] <=  b !=   (f[5:4] >  a) >>>  // y + z
  f; end endcase end 2'd2: begin r0[28] <=  (b ===  h[d[4:0]] <=  g) <  c; r0 <=  h[23]
      &&  h; end 2'd1: begin begin if (f +  f) begin r0 <=  f >>>  /* x */ 2 >>  9
      >>  9; end else begin r0 <=
 (d ? d :  b) /  5'd9  >>  2; end end end default: begin r0[21] <= h[17] >>>  1; end endcase end 3'b1?0: begin r0[22:11] <=  ~ (| g); end default: begin r0 <=  $signed(a ~^  (d[4] &&  f)); begin if ({PS} ~^  'h94 ~^  // y + z
  h *  b) begin r0[18:16] <= + b; end else begin r0 <=  k[6] <  d[5:4] &  (k ? s3 :  int'(g)); r0 <=  g ^  e ^~  b ? s3[1:1] ? 20'(a) :  e :  a; end end end endcase q0 <= r0 ; end
  always @(negedge clk) q1 <= f0((g ? 33'sh63da6d6f /* x */ :  s3[2:1]) ? a :  $unsigned(a), 16 +  e);
  t5 r2 = 1;
  always @(posedge clk) begin r2[3:2] <=  f; q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic bit signed [9:0] t3_0 = r0 // y + z
  < 
((b ? f[10:0] :  f) ==  // y + z
  f); automatic logic signed [31:0] t3_1 = - r0 !=  (d %  1 ^~  /* x */ (h |  d)); begin if (((r0[18:5] ==  t3_0)  - 
32'd4150487548) /  4) begin t3_1[22] =  {5'(t3_1[c +: 3] <<<  b |  h <  s3), f, k[c +: 4]}; begin if (b >  h &  a
<=  r0[c +: 2] <  (h &&  a)) begin casez (s3) -1: begin t3_1 =
       (b -  $signed(3'd0))%  1; t3_0[7:4] =  & (4'b111 ^~  d); end -2: begin t3_1 &= r2 >  g[10]; end default: begin t3_0 =  h ==  r2; end endcase begin t3_1 =  f[2] >>  /* x */ g[c +: 1]; t3_1 =  f0(e, r2); t3_0 =  &
(t3_0 -  e); end end else begin t3_0[5:3] =  ^ (b /* x */ -  a) !=  /* x */ a; end end end else begin casez (e[1:0] + 1) default: begin begin if (signed'(20) ? t3_1 :	 g) begin t3_1 >>>= a ~^  {t3_1}; end end end 3: begin begin if (f) begin t3_1[25] ^= a !=  3'b111 ^ 
      {a}; t3_0 =  {8'(b >=  r2)}; end else begin t3_1 =
 d[3] >=  + 0; t3_1 ^= - (t3_0[3:2] /  3); end end end 2: begin t3_1 =  ~^ $unsigned(h); end 0: begin t3_1[c[1:0] +: 2] =  k[3] *  d; end 3: begin t3_1[d[1:0] +: 1] =  - 5'd31 ? g :  $signed(k)^~  f +  PU; t3_1 <<<= f0(13
      >>> 
16'shac2, b >>  8); end endcase t3_0[6:6] =  - ($signed(r0) ^~  f[5]); end end t3_0 =  3'b110; q3 <= g ? !
b ^~  + f :  {PS, 10'(c !=  13), g} ; end
endmodule
