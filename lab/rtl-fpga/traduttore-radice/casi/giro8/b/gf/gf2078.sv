module gf2078(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [7:0] q1, output reg [0:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [30:0] r0 = 1;
  always @(posedge clk) begin casex ({a, b}) 2'b01: begin case (s3) 3'd6: begin r0 <=  b >= ((e[5] ? h[g[4:0]] :  k)<  /* x */ ~| a); end 4'd5, 0: begin r0 <=  a -  f[10:4]; end 4'd13, 1: begin begin if ((a	? f :  c) ? h ? c[3:3] ~^  f[c +: 2] :  c >  k[s3 +: 4] :  s3
      |  e) begin r0 <=  c <=  h[g[4:0]] ^ s3; end end end 4'd5, 1: begin r0 <=  | (d[0] <=  3'd6); end default: begin begin if (~& e ^  k ^  33'b1001000111001110011000110101101) begin r0[21:9] <=  f ~^  ~^ s3 %  5'd9; r0 <=  s3[2:2] /* x */ /  4; end end end endcase end 2'b1?: begin casex (c) 4'bx?00: begin r0[4] <=  f; begin if ((a ? d[7] :
       s3 >=  g) >>  1) begin r0 <=  (a &&  4'sh5 <<  5) &  $unsigned(| f); r0 <=  {11'((e ? h :  f) ||  32'd2113361587), a}; end else begin r0 <=  d[s3]; r0 <=  d *  h &  k[35:31] < 
d; end end end default: begin r0[17:3] <=  c; r0 <=  (b >>>  6 !=  // y + z
  s3[0]) >  h >>>  (c <<  3); end endcase begin if (h /  4 <<<  /* x */ 9'd78) begin begin if (k[14:10] <=  k[s3 +: 1]) begin r0 <=  ~| k &  (s3 ~^  c[3:3]) |  g; r0 <=  20'(h[a +: 3] &  h); end else begin r0[30:25] <=	 (h // y + z
  >=  PS) +  e[7:7]; r0 <=  {b, 1'(h ==  d), 5'(c)}; end end begin if (k) begin r0 <=  17; end end end end end 2'b10: begin begin if (k // y + z
  >>  (d  ^~  (a /* x */ ? b :  h[19:19]))) begin begin if ($signed(k[8])) begin r0 <=  d *  b; end else begin r0 <=  h <<<  2 &  h ? k :  d[s3] ^~  (b ~^  b); end end end end r0[c[1:0] +: 2] <=  d; end default: begin r0 <=  e[4:4] ~^  ~& k[26]; r0 <=
       ~& d; end endcase q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic signed [6:0] t1_0 = ~| e; automatic logic [11:0] t1_1 = ^ f; automatic logic signed [15:0] t1_2 = {PS, f[12:8], f} /* x */ <<  5; begin if (t1_1[5:4]) begin case (c) 5'd16, 0: begin t1_1[6:5] =  t1_0[6:0] <<<  7 ||  ~| (t1_0 |  b); end endcase end end t1_1[5] =  b >=  t1_2 +  f===  c; begin casez (c[1:0]) 2'b01: begin t1_2[15:15] >>>= (d -  t1_2 ? d[2:0] :  e) &&  ~ r0; t1_2 =  h[18:9]; end default ; endcase t1_2 =  $unsigned(c); t1_0 >>= 1'b1 ? a ==  & // y + z
  t1_1 :	 f; end begin if (~ 'h3) begin begin if (t1_2 ==  ~| b) begin begin if (h[25:8] <<<  (t1_2 ? r0 :  b)) begin t1_0 |= ~& k; t1_2[15] >>= e[7:4] <<  (b ^~  t1_1[2:2]) <<<  9; end else begin t1_0 =  r0; t1_2[1] <<= t1_0[6:4]; end end begin t1_0 = // y + z
   PU <  {f[a +: 3], f, f}; end end end end end q1 <= f[9:0] ; end
  t5 r2 = 0;
  always @(posedge clk) begin r2[2:2] <=  (^e ^~  a) > 
c[3:3] >>>  $signed(18); q2 <= r2 ; end
  reg [11:0] r3 = 0;
  always @(posedge clk) begin case (e[1:0] + 1)  2: begin begin if (4'(b)) begin r3[c[1:0] +: 3] <=  + {PU}; end end begin if ((h ||  s3 >   c) /  1) begin begin r3 <=  f[5:1]; r3 <= b |  (d[4:4] ? f[d[2:0] +: 3] &  r2[1:1] :  r2 >>>  2); end r3 <=   (5'd15 ? PI ||  c
      :  e) <<<  ((r0 ~^  k) <<   k); end else begin r3[d[1:0] +: 1] <=  {g[s3 +: 2], 5'(s3)} !=  32'd1742302894; end end end 2: begin r3[0:0] <=  f[9:8] <<<  1 ^ 
      20; r3[11:9] <=  3 <  g[a +: 3]; end 4: begin r3 <=  f; r3[10:8] <=  a; end endcase q3 <= r3 ; end
endmodule
