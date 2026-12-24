module gf13(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [31:0] q0, output reg [31:0] q1, output [63:0] q2, output reg [63:0] q3, output reg [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input [2:0] y); reg [4:0] t; t = a %  16; casez (s3)  4'd0, 0: begin t =  y inside {7, [5:42]}; t =  {6'(f), PS}; end endcase t -= (c ^  k) / 
      {d, PS, b}	<=  (b===  x[5:3]) &&  ((! d[6] ? s3 ? g[c +: 2] :  h
:  t) ? a -  // y + z
  c :  t); f0 = 8'b11100110; endfunction
  function automatic signed [7:0] f1(input signed [10:0] x, input [7:0] y); reg signed [15:0] t; t = b inside {1, [2:20]}; begin if (k) begin t[14:13] =  f[10:7]; end end t[1] =  (6 <<  4 ~^  s3) === 
      ~ (a inside {2, [5:31]}); t =  - a ? f[d[2:0] +: 2] :
 c >  (d &&  e[c[2:0]]); f1 = k[23:12] ||  /* x */ x inside {8, [2:66]}; endfunction
  wire signed [2:0] w0 = ~& ({PS, PU, 5'(a)}
      ^  d[7:6] >=  33'sh13f286e67);
  assign q0 = f0(!	k, s3 ==  ~| 32'd2015599485) & d /  4 /  PU +  d;
  always @(posedge clk) begin : b1 automatic logic signed [6:0] t1_0 = b ^  (s3 ^~  (f[10:10] ||  16'sh369f ? d[s3] :  b ^  0)); automatic logic [0:0] t1_1 = {PS, b, g}; automatic logic [30:0] t1_2 = (s3[2:2] <<  5 >=  k ^  (e &&  8'shb6) <<<  0) <<  9; t1_0 =  t1_2 -  ({f[12:4], t1_0, a} <<  8); begin if (4'((e[6:4] ^  10) <<  7) ? e +  /* x */ (& w0 ? 2 <  h :  f[2:0])
:  f[8] +  h[10]  >>>  d) begin t1_2 =  t1_1 <=  ~ (c <  b ===  ('hc5 // y + z
  ? t1_2[a +: 3] :  3'd4)); end else begin t1_1 &= k	%   f ^~  PN; end end q1 <= ^(t1_1 +  15 <<  (b
? 5 :  e)) ^~  f1(e[4:3], e >>>  k) -  /* x */ f ; end
  wire [35:0] w2 = {k, k[17]};
  assign q2 = f0((e ? $unsigned(f) :  {k, d[c[2:0]], g})>>>  // y + z
  0, a);
  int unsigned r3 = 0;
  always @(posedge clk) begin casex (c[1:0]) 2'd2: begin begin r3[27:24] <=  (!
a ===  $unsigned(s3)) /* x */ <<<  d[6:4] -  w0 &   (16'she116 // y + z
  ? c :  k); r3 <=
 $signed(a); case ({a, b}) 2'd0: begin r3[12:9] <=  w0 %  5  >=  ('1 /* x */ ^~  (e ? w2 :  a) ==  ~& f); end 1: begin r3[13] <=  {PU, g} *  {d[d[2:0] +: 3], h[18:10], 6'(w0  ? g : a +  g)}; end -1: begin r3[0] <=  (w0 ? {g[13:11], s3, 9'(5'b10)} :  c) === (4'd6 ^~  ^ c); r3 <=  h *  (b /* x */ <<<  k) || 
      (h -  (s3 ^  s3) ? k
      :  e); end default ; endcase end case (e[1:0] + 1) 2: begin r3[22:18] <=  d[6:5] /  (c // y + z
  ^~  h); end 4: begin r3 <=
 (a ===  f <<  6) +  (b |  f <  'he5 || 
      d[s3 +: 3] -  k %  5); end default ; endcase end 2'd3: begin begin if ({a, 5'(c !=  k * 	(g ==  k)), PU}) begin r3 <=  k[a +: 4] >>>  10 <<<  3; end else begin r3[25:12] <=  + (s3 ? b <  d[d[7:5]] :
 h[19:9] <<<  7); case (e[1:0] + 1)  4: begin r3[28:28] <=  & e !=  {w0, PS, f[9:3]}; r3[28] <=  h /  8 >>  8 ? + (w2 >>>  5) :  w2[d[2:0] +: 3]; end 4: begin r3[29:20] <=  - ((d[c[2:0]] ? w2 :  d) >> 5); end 0: begin r3 <=  $signed(e[a +: 4] ? w2 // y + z
  *  c	-  (d[7:7] &  s3) :
       a); r3 <=  w2 <<  (w0? {3{s3}}:  e) ^ 
      f; end endcase end end begin if (- 4'(^ 32'b101010010010110001100101001110)) begin r3 <=  | (& w2[33:32]	^~  f1(b, f)); end end end -2: begin begin if ({8'($signed(a)), c}) begin r3[25] <=  s3 <  ({s3} ? b :  (b >>>  5) %  4); end end end default ; endcase q3 <= r3 ; end
  int unsigned r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= 10; else casez (s3) 0: begin r4[d[1:0] +: 2] <=  & (b // y + z
  &  h[17]) ~^  ((d &  c) %  /* x */ 7 ? byte'(w2) %  1'd0 :  18 / 	2); end default ; endcase
  always @(posedge clk) q4 <= r4;
endmodule
