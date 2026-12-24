module gf11_c3 #(parameter N = 8, parameter signed [5:0] K = -17) (input clk, input signed [8:0] x, input [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf11(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg signed [32:0] q1, output reg signed [12:0] q2, output [35:0] q3, output reg [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [15:0] t; t = {g}; casex (d[7:5]) 3'b?10: begin begin if (+ y) begin begin if (^ g[14:3] ? (h ^~  g) -  y[7:5] :  ~ c) begin t[15:9] =  x ? g :  e <  e; t <<<= & (~ a) &  a; end else begin t =  a
& 	'h1; t[12:12] =  y +  ~ a &  g; end end begin if ({h[27:12]} +  byte'((x[10:9] ==  e[d[2:0] +: 1]) >  $unsigned(d[s3 +: 2]))) begin t =  k inside {2, [4:62]}; end else begin t =  ~& x
/  1; end end end else begin t =  {PS} <  x[s3 +: 1]; begin if ((s3 ? + f :  g)	>>>  3 ||  ~| t[15:15]) begin t =  h inside {3, [2:36]} !=  (~ // y + z
  h <  d[5:3]) >>  0; end else begin t =  f[s3 +: 4] ^  (~ 2'sh2 &&   y[a +: 4] inside {9, [2:55]}); t[12:3] =	 t >>>  5 <  (g !=  f ? c ? t :  d :  h[a +: 3] ^~  33'sh5d2d769f); end end end end end 3'b010: begin t[8:8] =  ~^
      1 >  b; begin if (t ? x <<<  9 /* x */ :  b /* x */ +  s3 >=  f) begin t =  (c ===  8'sh6c) >=  (f[8:4] ? + b :  20'(d[c[2:0]])) ? c :  + ('0 <  s3[1:1]); end else begin t =  e^~  /* x */ ({g} ? y ==  {PS} :  (g ? d :  y) ===  k); t[14:14] >>= (b // y + z
  <=  s3[0] >=  c) / 
      1; end end end default: begin casez (d[7:5])  3'd5: begin t[2] =   (t ? e >=  4'b1010 :   ~| (c >>  PI))~^  {8'((d[a +: 3] ? b :  k) ==  k), PS, g}; t *= d; end 3'b?1?: begin t =   ! (!
c[3]); end 3'b011: begin casex (c[1:0]) 2'b00: begin t <<<= (h[31:28] ? d[d[2:0] +: 4] :  {PU}) ==  y[6:3] inside {0, [0:9]}; t &= a +  {k, c[c[1:0]], f}; end default ; endcase casex (e[1:0] + 1) 0: begin t >>>= (((c ? f[12:10] :  d[a +: 1]) ^ (e || 
      e)) >=  (h // y + z
  >=  4'd2)) <<<  5; end 4: begin t |= f inside {8, [0:11]}; t =  - (a !=  (s3 ===  1'd1)) +  c; end 2: begin t[8:2] -= a == 	3 ? (a inside {3, [3:73]}) +  (a  >=  b) :  h[22]; t[1] *= s3 ^~  h inside {6, [0:12]}; end 2: begin t -= {f[c +: 4]} >  a; end default: begin t[14:14] =  | ((b ? b :  t[c]) /  ~| e <<<  (x[s3 +: 2] ? c :  c)); t[3:3] *= t ==  k ^~  // y + z
  y; end endcase end endcase end endcase f0 = e % 3 <=  h /* x */ ^  (g ? b inside {9, [1:73]} :  - t); endfunction
  reg [7:0] m0 [0:7]; always @(posedge clk) begin if ((a	? f :  33'd1257093258) >>  3  > 	(1'd1 &  (k[20:12]
      |  b)) &&  (b <<  3 ||   h) ===  f0(c, k[30:9])) m0[s3] <= c /* x */ <<  {PS, f}; q0 <= m0[c[2:0]] * d; end
  always @(negedge clk) q1 <= $unsigned(b) ? f0(e[1]
      <  (h ==  c), ~& (b ^  4'sh7)) /* x */ :  g;
  always @(posedge clk) begin : b2 automatic logic [15:0] t2_0 = {PU, d, c} %  16; automatic logic signed [7:0] t2_1 = d; automatic logic signed [6:0] t2_2 = e ? a >> 
      7 >  k[38:12] *  d ^~  // y + z
  f[6:3] /  8 :	 g <<  k >>  a; t2_0[9] =  h; t2_2 =  ('1 + g &  + (t2_1 ^~  t2_2[5:2]))<=  (a ? unsigned'(f[a +: 2] -   h) :  ~| f); t2_0 =  ~^ (t2_1 >=  (s3 &  'h1ac46ae) ? a &  $signed(h) : // y + z
   $unsigned(t2_0 !=  t2_0)); q2 <= k ^~  (h[10:1]	~^ 
      h) ^ 	a +  e[6:4] ; end
  gf11_c3 u3 (.clk(clk), .x((b inside {1, [0:36]}) >  (k |  d[0] >=  '1) ? (a ? $signed(f) :  s3) // y + z
  ? s3 :  d[c +: 3] :  {c, d}), .y(e ^~ {d[2:0]}), .v(q3[19:0]), .z(q3[35:20]));
  reg [31:0] r4;
  always @(posedge clk) begin r4[25:11] <= ! (d[2] ? k[34:32] :	 k[d[2:0] +: 2]) - f; q4 <= r4 + 1; end
endmodule
