module gf34(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [31:0] q1, output reg [12:0] q2, output reg signed [63:0] q3, output reg signed [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= b;
  reg [6:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else begin if ('h2) begin begin if (e) begin begin if (h >>> 3) begin r1 <= /* x */  (g ~^  /* x */ h[30:28]) >>  9'sh8a; r1 <=  b /  s3[2:2]; end end end else begin r1 <=  a inside {3, [3:71]}; end end begin if (f ^~  (f inside {5, [5:45]} ^   32'd2473644788 *  f) ? a :	 b *  b ||  k) begin begin r1[5] <=  (b ? f <=  e : 2'b1 /  3)	? a >>>  b :  {b, d, k} // y + z
  +  d; r1 <=   {2{h}}
+  a; r1[6:5] <=  'h4 ^~  f ~^  (5'sh8 ~^ 
k[26:11]); end end else begin r1[6:4] <=  d inside {1, [4:90]}; casez (s3) 3'b001: begin r1 <=  $unsigned((b !=  b) * 	k ? s3	:  d[s3] ==  e[6:2]); r1 <=  e inside {7, [1:74]}; end default ; endcase end end end end
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic [0:0] t2_0 = (c inside {5, [3:70]}	? f[7:4] :  d) ===  k // y + z
  >=  a ~^  ((c[1:0] ? e :  16) >=  k %  k ? k :  (f[6:6] ? h :  c)
      ? f :  a >>>  5); automatic logic signed [2:0] t2_1 = k; automatic logic signed [3:0] t2_2 = 32'd938097593; begin begin if (t2_2[2] +  (h <=  (t2_2[c[1:0]] inside {7, [4:26]}))) begin begin if (c) begin t2_2[1:1] =  r1 ~^  t2_0
>  e[s3 +: 1]/  16; t2_2[3:3] =  s3 ? 4'(g &&  t2_0) : t2_0 ^~  e; end else begin t2_0 >>>= ~^	d >=  (f <=  t2_1[2:0] /  f); t2_1[0] *= c /  & {11'(t2_0), 3'(5'd9), t2_0} <=  k; end end end else begin t2_1 =  & (t2_1 ===  (g ^  b)) <  (k  -  (e +  a) <  {r1} /* x */ <<  /* x */ (f ^~  f)); begin if ((f[d[2:0] +: 3] >  $unsigned(g[a +: 2]) ? signed'({s3, a}) :  b) <<<  8) begin t2_2 = // y + z
   t2_0 ===  k; t2_1 =  {3{4'(r1 ? g :  t2_0)}}; end else begin t2_0 =  c inside {9, [5:77]} &   f >  (t2_2 ==  k[39:27] ||  {t2_1}); end end end end begin if (!  a ==  (b inside {7, [2:79]} ^  g)) begin t2_1 <<= $unsigned(a) -  d; end else begin t2_0 =  c; end end end t2_2 <<<= s3[1:0] inside {9, [3:72]} ||  a; t2_2 |= ~ e ? g[8:5]
      |  8'b10011001 ^~  c &  t2_1[1] :  (b &  s3[2:2] >=  g) <<<  {PU, d}; begin begin casex (d[7:5])  3'b0x0: begin t2_0 =  6 <=  $signed((d !=  e) /  2); end endcase end t2_1[2:0] =  ~& (r1
<<  9); end q2 <= k ; end
  reg [31:0] w3; always @* begin w3 = ! (! f); w3[31:27] =  k[16]; end
  always @(posedge clk) q3 <= w3;
  always @(posedge clk) begin : b4 automatic logic signed [31:0] t4_0 = k; begin if (h[21:20]) begin begin if (d) begin t4_0 ^= (d[7:3] & 14) <=  {h}; t4_0[1] =  {2{t4_0}}; end else begin t4_0 <<= & (w3 inside {5, [1:33]}); end end case (s3) -1: begin case (d[7:5]) 3'd2: begin t4_0[0] =  (w3 |  (+ e &&  16'd6177 & 
s3)) ===  {k, c}; end 4'd0, 1: begin t4_0 =  d inside {9, [4:49]}; t4_0 <<= s3 ~^  (f[a +: 1] ? g[15:7] >>  2 >>  2 :  w3 %  8); end 3'd6: begin t4_0[7:1] =   ({b} <=  t4_0) %  5; t4_0 >>>= b inside {8, [3:82]} !=  'h42018e3 <<<  4 | 
      c[3:2]? s3 :  g; end -3: begin t4_0 =  w3; end default: begin t4_0 =  g; end endcase begin if ($signed(t4_0[18:16])) begin t4_0[3] >>>= b !=  (t4_0 inside {2, [5:43]} ==  c[2:0]); t4_0 &= '0/  5; end end end default ; endcase end end t4_0[4:1] =  r1 inside {9, [5:32]}; begin t4_0[d[1:0] +: 4] <<= a ? s3 /  8 :  {k, r1, r1[6:3]}; begin if ($signed(a) ||  g >=  1) begin t4_0 =  {12'(&
      d[s3]), a}; case (d[7:5]) 6: begin t4_0 =  {r1, s3, PU}; t4_0[23:1] =  2 + {k, t4_0}; end default: begin t4_0 += f ? s3:   $unsigned(16'shc130); t4_0 =  b; end endcase end else begin t4_0 <<= e /* x */ <<<  9; t4_0[17:6] =  e |  h[g[4:0]]; end end end q4 <= ~| (~&
(t4_0[11:8] >>>  4)) ; end
endmodule
