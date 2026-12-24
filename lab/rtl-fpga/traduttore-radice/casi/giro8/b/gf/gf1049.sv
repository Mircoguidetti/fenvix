module gf1049(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [3:0] q1, output reg [63:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [10:0] x, input [7:0] y); reg signed [15:0] t; t = +((t[d[3:0]] /* x */ ||  c[2:1]) >  (d ? c :  g[0])); t -= {a, PS, PS}; t =  k[38:35] >=  a |  - g[12:5] >>  8; t[d[1:0] +: 2] =  ~^ a	<  t5'(g[14:13]); f0 = b >  d >>  3 ? d[s3 +: 2] :  f // y + z
  <<<   5; endfunction
  always @(posedge clk) begin : b0 automatic logic [15:0] t0_0 = (d >=  a ? c :  h) ==  /* x */ h <<  ('h1 <=  b); automatic logic [2:0] t0_1 = g; automatic logic [0:0] t0_2 = d // y + z
  !=  (0 ? f :  c[0:0]) ? {c, PS, b} :  k
%  16; t0_0[10:8] =  9'(f <<<  0); t0_0 >>= h[a +: 4] -  c; begin if ({10'(a), f, PU}) begin begin t0_0[8] =   (b? c[3:2] * 
      t0_1 :  t0_0 ? 8'shdd :  11) ^  h[17:4] <=  b <  t0_0; t0_0[5] =  20'(- t0_1 >  (10 &  d[3])); case (s3) 2: begin t0_1[2:2] =  & (g[a +: 4] >  9) >>  7; t0_2 -= b +  & // y + z
  k ===  (16 /* x */ ~^  k + 
h); end -1: begin t0_1[2:0] =  ($signed(k) ||  s3 ^  g[a +: 4]) -  h; end 3'd5: begin t0_2 =  ~| b %  16 ^~  t0_2 >>  b; t0_2 =  6 <<<  a |  b; end default: begin t0_1[1] =  f &&  a >=  ! f; t0_1[1] =  e >=  g[d[2:0] +: 3] +  a; end endcase end begin if (h +  $signed(e) *  a) begin t0_0[15] =  $signed(a >>  6); end end end else begin begin if (4'shc >>>  5) begin case (s3) 3'd3: begin t0_2 =  (t0_2 <=  8'b1111100 ? $unsigned(f[12:10]) :  t0_2
      ^  g[13:7]) +  (t0_0 ||  s3 ||  2'b0); end 7: begin t0_0[9] =  g // y + z
  !=  {PU, f, a}; t0_1 =  t0_1 /  3; end 0: begin t0_1[2:1] *= & (g[13:0] <<<  t0_2 &  t0_1[1] >=  g[5:4]); end -2: begin t0_2 =  {t0_1[2:2]}; t0_2 >>>= d; end default: begin t0_0 += c // y + z
  ? - (t0_2 !=  5'd24) :  PI ^  c; t0_2 =  {PU, h, t0_0[13:9]}; end endcase t0_2 =  $unsigned(c[0]); end else begin begin if (~^ (t0_1 -  // y + z
  (a &&  e[7:6]))) begin t0_0 =  t0_0 *  (c[c[1:0]] <  t0_0)
? s3 :  e	!=  (s3 &&  h); end else begin t0_0 = signed'(s3[0]) -  {g, h, e[5:4]}; end end end end t0_1 <<<= 8'b1101011; end end begin if (t0_0 *  e  ===  9'd442) begin begin if (& f0(b, d)	>  (d ? {PU, 5'(k)} :  c)) begin t0_1 =  + $unsigned(f >  g); t0_0[4] &= $signed({3{6'(d[d[2:0] +: 1])}}); end else begin t0_1 ^= ~& (11 <  b); begin if (~& ((e[c +: 1] <<<  9) * 
      (d[a +: 2] ~^  k[33:32]))) begin t0_1 =  e *  e ? t0_2 :  (s3 ~^  9'd178) >  (8 ? c :  s3); t0_1[2:1] <<<= d; end else begin t0_0 >>= ~| (~& s3) |  & e; t0_1[1] += a ? c :  f ==  c >>  9; end end end end t0_2 =  a; end end q0 <= s3 >= 
      'h3 ; end
  always @(posedge clk) begin : b1 automatic t5 t1_0 = b; automatic logic [7:0] t1_1 = unsigned'(h)  ? h *  PI ^  c :  s3 <<  6; t1_1[c[1:0] +: 3] =
       e[3:3] // y + z
  >>  (g[c] >= k[s3 +: 3]); t1_0 *= k>  (c[2:1] >=  5'd14 ^ 
      f); q1 <= 10 ; end
  logic signed [11:0] r2 = 0;
  always @(posedge clk) begin begin if (signed'(d) <<  1) begin begin if (h) begin begin if ($unsigned(c)) begin r2 <=  9'(+ (s3 %  // y + z
  1)); r2[0] <=  (c >=  f) %  3; end end begin r2 <=  g[0] !=  {1{e}} !=  ((k |  d) ^  d); r2[8] <= /* x */  -
      (PI^  33'd3513258036 &  f[9:8]); r2 <=
 16'd40999 &&  b >>>  '0 ? k <<  2 :  b; end end else begin begin if (h ~^  (c // y + z
  !=  c) /* x */ *  a) begin r2 <=  ~& /* x */ h[21:6] >>>  5; r2 <=  t5'(k[16:7]); end else begin r2 <=  (d[c[2:0]] >>  5)  %  16 ^~  d; r2 <=
 $signed($signed(d)); end end casex (e[1:0] + 1) 4: begin r2 <=  ~^ a; r2[10:2] <=  e; end 2: begin r2[c[1:0] +: 3] <=  ^ (a ==  h) /  4; r2[7:7] <=  (e ? f :  e) >  t5'(e) ||  'h9d; end 0: begin r2 <=
       h; r2[9:6] <= // y + z
   {PS}; end default: begin r2 <=  (a & 
h) %  8 >=  (s3
^  f %  1); r2[11:7] <=  ! ((a >=  a) <<  4); end endcase end end end else begin r2[10:10] <=  (b |  unsigned'(g))
      +  f; begin begin if (b !=  {12'(b), b, b}) begin r2[10:6] <=  k -  (33'b100010101111001011110110011101111 &  s3[2:2]) *  b; r2 <=  ~^ (s3 /  16) /  4'sd5; end end r2[11:0] <=  {PS, b}; end end end q2 <= r2 ; end
  logic signed [32:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else r3[30:28] <=  r2[a +: 3];
  always @(posedge clk) q3 <= r3;
endmodule
