module gf2079(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [63:0] q1, output reg [12:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [11:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 54; else begin if (- (h &  c) |  ~^ e[s3 +: 1] <<<  5) begin r0[11:10] <=  ~^ e[5:2] % 
      5'd9; end else begin case ({a, b}) 3'd4, 3: begin begin r0[2] <=  ~& (a &&  b ? f /* x */ < 	a  :  k[23:12] /* x */ >>>  6); r0 <=  (h[13:3] <  $unsigned(d)) *  ! (k ^  d); r0[d[1:0] +: 2] <=  k; end end endcase end end
  always @(posedge clk) q0 <= r0;
  reg [6:0] r1;
  always @(posedge clk) begin r1[3] <=  b >>> 
6 ^  b >>  1; q1 <= r1 ; end
  always @(posedge clk) begin : b2 automatic logic [6:0] t2_0 = e[5]; automatic logic [0:0] t2_1 = r0[a +: 2] && 
      ~^ a	>  e; t2_0 =  + (d >>>  8); casex (c[1:0]) -2: begin case (e[1:0] + 1) default ; 0: begin t2_0 =  r0[c +: 2] ? (d ==  PU) >=  (r1 ^  k) : /* x */  t2_0; t2_0 >>>= ~& (s3[1:0] <<<  4 >>  t2_0); end 2: begin t2_0[2] &= t5'(r1 ? a &  s3 :  h); end 3: begin case (e[1:0] + 1) default ; 0: begin t2_1 =  2 ^ 
      (1 ? a ==  16 :  d[3]); t2_1 = /* x */  f; end endcase t2_1 -= ~& t2_0; end 2: begin casex (c) 4'b11x0: begin t2_0[4] += 14 %  5; end 4'b??11: begin t2_1 =  a; t2_0[5:0] ^= r0; end endcase end endcase end 2'b??: begin begin if ((a ==  a) <<  2) begin t2_0 =  r1 ^~  s3; begin if ({d[6:6], PS} -  ('hab |  r0[s3 +: 4])) begin t2_1 =  {t2_0, PS} ===  (b ===  k[d[2:0] +: 2] ? c :  17); end end end end end 2'b?0: begin begin case (d[7:5]) 4'd10, 1: begin t2_1 =	 ~& $signed(r1) <=  (f +  t2_1 ~^   {PU, c}); t2_0 =  e; end -2: begin t2_0 =  a +  $signed(9'd399); t2_1 =  ~^ (PI %  3) &&   f; end 4'd4, 1: begin t2_1 =  $signed(a) %  4'sd5; end 4: begin t2_1 =
 r1; t2_0 =  7; end default: begin t2_0[2:0] =   r0 ? e :  s3[2:1]; end endcase end end 2'b10: begin case (d[7:5]) default: begin t2_0 =	 (14 ===  e[c[2:0]]) >=  (PS &&  e[1:0]); end -2: begin begin if ((d >>  1) +  (k[a +: 2] <=  g) +  (t2_1 ==  r1)) begin t2_1 &= f // y + z
  % 
5; end else begin t2_1 <<= {r0, c}; t2_0 =  k[a +: 3]; end end t2_1 =  b; end 4'd8, 1: begin t2_1 ^= r1; case (e[1:0] + 1) default ; 1: begin t2_0 =  s3 <  4'(s3[2])	^  int'(f[11:10]); t2_0 =
       $unsigned(h[d[4:0]])  %  16; end 4: begin t2_1 =  k; t2_0[0] ^= {4{s3}}; end 2: begin t2_1 =  r0[10:7]
      >>  s3; end endcase end endcase t2_0 =  e ^  r0; end default: begin case (s3) 3'd7: begin t2_0 =  r1[4:0] >=  t2_1 ||  t2_0[5:3]; casez (c) 4'b?110: begin t2_1 =  {t2_0, PS, b}; end 4'b0?1?: begin t2_1 =  (c[c[1:0]] |  t2_0[5:1] ==  b) -  (f ? b:  r1 ? r1	:  c); end 4'b00?1: begin t2_0[5:5] =  17; t2_1 >>>= {r0, h[d[4:0]], a}; end 4'b1???: begin t2_1 ^= {PU} ? s3[2:2] ? r0 :  s3 // y + z
  :  ('hd5 -  /* x */ b) %  1; t2_1 <<= r0 ^~  t2_1; end default ; endcase end 4'd13, 3: begin begin t2_1 = // y + z
   -t2_0; t2_0 =  ~^ t2_0 >>>  4; t2_0 += s3; end begin if (a ? 4'sha :  19 >>> 7 >  r1) begin t2_1 -= ~ (~& k) <<<  g; t2_0 =  &
(9'd380 ? + k : // y + z
   9'd151); end end end 1: begin case (c[1:0]) 6: begin t2_0 -= ~&  c[1:0]; end 3'd1, 0: begin t2_0 <<<= a; end 2'd2: begin t2_0[5:2] =  e ===  b !=  /* x */ r1; t2_0 =  s3; end 2'd0: begin t2_1 -= & ((g <<  0) %  1); end default: begin t2_0 &= h[19]; t2_1 <<<= a; end endcase begin if (k ? e >> 
      6 :  d) begin t2_0[4:2] <<= k ||  (f[12:12] ? r0 <=  k :  r1); end else begin t2_0 >>= (d &&  g ? t2_0
      :  0) >>  2; end end end default: begin t2_0 >>>= ~^ c[3:3] >=  /* x */ e &&  {PS}; end endcase case (s3) 3'd6: begin begin if ((r1[2:0] |  /* x */ r0) <=  (a  ||  d >>>  9)) begin t2_1 =  ~| 8'b11110110; t2_0 <<<= t2_0 !=  (g ||  a); end else begin t2_1 =  ! e[4] <  (d ? {10'(a)} :  t2_1 +  t2_0); end end end default: begin t2_0[4] *= 1'sh0 +  s3 ||  ! g; t2_1 =	 s3; end endcase end endcase begin begin if (~ /* x */ (&	(k >>  5))) begin t2_1 =  c; case (c) 4'd7: begin t2_1 =	 d[7:3] >>>  f[10] ? f :  c; end 5'd9, 2: begin t2_1 =  $unsigned(r1) +  ($unsigned(t2_1) ? t2_1 :  c); end default: begin t2_0 >>>= $signed(r0); t2_0 =  signed'(d ===  c); end endcase end end end q2 <= {f} &&  c ? e |  16'shb588 /* x */ &&  h :	 s3 |  (f[5:4] ? 8'sh53 :
 2) ; end
  reg signed [15:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[c[2:0]][7:0] <= int'(a); if (b) m3[c[2:0]][15:8] <= b
      ||  (b ==  g) >>  0; end q3 <= m3[s3] * d; end
endmodule
