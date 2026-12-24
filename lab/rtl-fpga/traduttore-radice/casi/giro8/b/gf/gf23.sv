module gf23_c2 #(parameter N = 9, parameter signed [5:0] K = -13) (input clk, input signed [7:0] x, input [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = K + y;
endmodule
module gf23(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg [63:0] q1, output [35:0] q2, output reg signed [12:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic signed [7:0] t0_0 = $signed(g[15:15]); automatic logic signed [7:0] t0_1 = t5'(b ||  g); t0_0[4:0] = // y + z
   (33'shf08d8d89 %  /* x */ 7
^~  f -  /* x */ b ==  9'sh184)
&  ('0 &  - (t0_0 <=  e[s3 +: 4])); casez (c) 4'b0??0: begin t0_0 =  ^ (| h); end default: begin begin if (c===  (a | c)) begin begin if (~ {e}) begin t0_1[2] <<= b inside {8, [3:84]}; {t0_1, t0_0} += e &  b <=  ($unsigned(f) <  5'sh6); end else begin t0_0 |= (f &  b) +  f[5:2]; end end begin t0_1 += $unsigned(e[3]); end end else begin t0_0[5] =  (t0_1[2:2] inside {5, [5:65]})
>>  3 !=  PU ^  h[2] &  (e ? c /* x */ &  k[c +: 1] : /* x */  f); end end begin if (c[2:2] ==  h %  4) begin begin if ({6'(& h)}) begin t0_1 =  ~ (~ (20 >>  6) ~^  h); t0_0 =  e ~^  ($unsigned(b) ? a :
 b) <<<  6; end else begin t0_1 =  a >  ~ (h +  a
      >>>  2); end end begin if (d >  + g) begin t0_1 =  ((d ? e[6:6]: // y + z
   $unsigned(b)) - byte'(f)) / 	^ f; t0_0[7:3] >>= (t0_1 ===  k) +  s3 <<< 	(k <=  g) /* x */ ~^  // y + z
  $unsigned(f); end else begin t0_0[c[1:0] +: 4] =  d[1:0]; end end end else begin t0_0 =  $signed(c ^ 
t0_0 ^  e +  a); end end end endcase begin if ((k &&  'h4) !=  g[d[3:0]] ===  k[34:19] ~^ (8'sh4e &  f)
<<  0) begin t0_0 =  (h |  $signed(b >  e)) -  t0_0[5:4]; t0_1[4:2] += ~|
      (& a <  t0_1[7:3]); end else begin begin begin if (! 9'({PS} >=  (f <  t0_0))) begin t0_0[1] =  (~ d >=  t0_0) <<<   1; end end casex ({a, b}) 2'bx1: begin t0_0 =  a inside {4, [0:42]}  ||  t0_1 |  c; t0_1[5:0] ^= (2'd0 >>>  (f[c +: 2] inside {9, [4:59]}) >>   17) +  (d
? 2 /* x */ :  g ||  f); end 2'bx?: begin t0_0[6] =  h ? k :   b; t0_0 -= (s3 |  f inside {7, [5:67]}) <<<  (4
      &  int'(f) ? 8 ? c <<<  3 :  1'd1 <=  /* x */ b :  g); end -3: begin t0_0 =  ~^ k; t0_0 =  ~& (c[3] *  s3[1:1] ===  (k ^  a)); end default: begin t0_0[3] =  18; end endcase begin if (5 <<  5) begin t0_1[c[1:0] +: 4] =  b; t0_0 =  (c[3:0] ===  c[3:3]) -  ((g inside {3, [2:73]} ^~  a)  >  (b ||  4'(c))); end end end t0_1 += $signed(c |  t0_0[c +: 2]) |  (c? 33'd11720902 :  g); end end q0 <= t0_0[5:3] <=  (f ? 17 <<<   3 :  h) >>  6 ; end
  byte r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PU; else r1[6] <=  + {2'(e), h};
  always @(posedge clk) q1 <= r1;
  gf23_c2 u2 (clk, {PU}, g[11:11] ^  a inside {0, [0:79]}, q2[15:0], q2[35:16]);
  logic [31:0] w3; always @(*) begin w3 = (16 <<<  1) *  5'sh13; w3 =  r1; begin if (f) begin begin if ((19 /* x */ %  5  ||  '1) <=  ((b ~^  f) <=  (g == 
      d)) |  (d |  b)) begin w3 <<<= a; case (s3) 4'd5, 2: begin w3[29] =  ~^ c; end 4'd6, 1: begin w3 =  $signed(s3); w3 >>= e[d[2:0] +: 3] >  (k == (c[3:3] !=  w3[g[4:0]] *  3'b10)); end 3'd4: begin w3 =
       8'b10000111 <<  (c inside {7, [1:52]}); end 3'd3: begin w3[21] =  ! e &&   (r1
      ? a :  g); end default ; endcase end else begin w3 =  w3[d[4:0]] >=  b; w3 =
       h >  h[22:9] ||  - (d <=  2'd0); end end begin if (~| (! int'(r1[s3 +: 1]) ? e[6:5] >=  (k &&  d) :  ~ {h[14]})) begin w3 =  5'b10000; end end end else begin w3 >>>= ~^ b; begin w3 =  a ~^  r1 |  8'she9 >>  3; end end end end
  always @(posedge clk) q3 <= w3;
  always @(posedge clk) begin : b4 automatic logic [6:0] t4_0 = $unsigned(4'sh6) ==  ! k; automatic t5 t4_1 = (d inside {4, [5:83]}) >>  0; automatic logic signed [2:0] t4_2 = (d ? d[1:0] :  h) ~^  k[c +: 1] >> 
9 >>>  6 || d; t4_0 =  f inside {6, [4:85]}; t4_0 &= g >>>  1 !=  $signed(k) ? h %  1 // y + z
  ^  f[c +: 3] :  c >>  9; {t4_1, t4_0} += t4_2 +  (d ? e[7:6]	-  a &&  d :  (h &&  t4_2) |  t4_0); q4 <= b inside {8, [5:18]} ; end
endmodule
