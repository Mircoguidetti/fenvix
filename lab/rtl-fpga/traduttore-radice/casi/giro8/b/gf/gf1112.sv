module gf1112_c2 #(parameter N = 4, parameter signed [5:0] K = -13) (input clk, input [32:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = ~y;
endmodule
module gf1112(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg signed [3:0] q1, output [35:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [7:0] x, input [2:0] y); reg [4:0] t; t = $unsigned(3'd4 % 
      3); t =  (s3 // y + z
  ? a :  g) ? t *  a :  33'b111000101000111100001110000000; begin t =  $unsigned(k[15:11]) >=  // y + z
  (c ? k[38:35] >=  c :  s3[2:1]); case (s3) 4'd0, 2: begin begin if (k[32:15]	==  x >>  x[s3 +: 2] <<<  0) begin t =  t[3:2]; t =  b; end else begin t = // y + z
   b ||  x; end end begin if (unsigned'(h[a +: 4] ? f >=  y :  x)) begin t =  a; t[0:0] =  s3 <<< 
      0; end end end default ; endcase begin begin if (t ||  // y + z
  d >  4'sh2) begin t[3:3] <<<= - (!  ('h76 ? a :  '0)); end end begin t[4:3] =  b; end t <<= $unsigned(d ^~  'h2e) &  a; end end t =  (g[12:0] | f[12:12] ? x >>>  5 :  e) -  /* x */ x; f0 = (f &&  a== 
      f) &  signed'(17); endfunction
  function automatic signed [9:0] f1(input [3:0] x, input signed [2:0] y); reg [8:0] t; t = - (+(b <<  /* x */ 6)); t[8] =  y
      +  t -  /* x */ (t  >>>  5); t >>= & c[2:2]
~^  h[31:15]; f1 = ~& (d <<  0); endfunction
  logic signed [32:0] r0 = 1;
  always @(posedge clk) begin casez (s3) default: begin casez (d[7:5]) 3'd3: begin begin r0 <=  ~^ (g~^  (g ~^  k[33])); end end 3'b?01: begin begin if (c ~^  c &  ~ d[5:2]) begin r0[24:5] <=  a; r0 <=  ! (f <=  a); end else begin r0[8] <=  $signed(b); r0 <=  ~& (~^ d)
      ? $unsigned(d) ? h[4:1] - 
      s3 :  h :
 (0 <=  18) -  1'b1; end end end 3'b?00: begin r0 <=  $unsigned(& (6 ^~  f)); begin if (s3) begin r0 <=  ! d; r0 <=  (d ? a
      :  15) ~^  e; end end end 3'b?0?: begin r0 <=  ($unsigned(b) &&  PS) ~^  ! c; end default: begin begin if (^ ((a
      ||  19) ^~  k)) begin r0[29:16] <=  32'b10000001110101111100101110111000; end else begin r0 <=  d; r0 <=  ~^ (! // y + z
  d[4:4]) ? f[d[2:0] +: 2] :  f; end end end endcase r0 <=  e[2] +  e ==  e ~^  g >  g[3:0]; end 3'b01?: begin r0 <=  a; casez ({a, b}) 2'b0?: begin begin if (a >=  9'sh1fe) begin r0 <=  +
      (a ? b :  h >>>  1); r0 <= b <=  e[7:4] &&  b ^   a; end else begin r0[22] <=  $signed(h[g[4:0]] |  f ||  g); r0 <=  f ? g >=  $unsigned(g[1]) :  g; end end r0 <=  {c} >  c ? 17 :  $unsigned(a) ||  /* x */ b; end default: begin r0 <=  d; end endcase end endcase q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic [0:0] t1_0 = b; automatic logic [30:0] t1_1 = e[7:7]
%  7 ^~  int'(k); automatic byte t1_2 = (b ||  c[3:3] <<<  7) |  {e}; casex ({a, b}) 2'b11: begin begin if (~| f) begin begin t1_2[d[1:0] +: 1] += (a ? r0 >  h[g[4:0]] :
       ! t1_2) ===  (16 ^  f) >  t1_2[2]; t1_1 =  c[0] >>>  3; end begin t1_2[3:3] =  s3===  & ('h83 ||  k); end end else begin begin t1_2[5:2] =  e[2:2] !=  d[6:4]; t1_2[6:6] &= g; end end end t1_1 ^= g; end default: begin t1_0 =  f /* x */ ^  $unsigned(f	? h :   r0[31:17]); t1_0 =
 ^ (! t1_1); end endcase begin if (a ||  {f[12:12], 8'(4'sh5), PS} <=  d[c[2:0]]) begin case (d[7:5]) 3'd3: begin t1_2[3:1] =  h[13] ? r0 :  9'b100010101; begin if (a % 	4'sd5 ^  t1_0) begin t1_1 =  t1_0 -  a &&  t1_2; t1_0 ^= (e ^~  {2'(f[11:4]), PU}) +  (- /* x */ t1_0 >>  t1_0); end else begin t1_0 <<<= k; end end end 3'd0: begin begin t1_2[7:7] =  g <=  {9'('haf), d} |  g[c]; t1_1[d[1:0] +: 1] *= $signed(a >=  r0[22:0]) ? d  : (t1_0 ^~  e[d[2:0] +: 2]) /* x */ +  b; t1_1 =  unsigned'(k[39:22]); end end default: begin t1_0 -= PN >=  (f1(t1_2, r0) ^~  k[d[2:0] +: 3]); t1_0 <<<= $signed(h	? b :  g); end endcase t1_0 =  ~& ((8
? 9'b110010101
      :  k[25:9])>=  s3); end end case (s3) 4'd7, 2: begin casez (c) 4'b0?1?: begin casex (d[7:5]) 3'b0x0: begin t1_0 &= b; t1_1 <<= (a >>>  4) /  1 ^  r0; end 3'b0xx: begin t1_2 *= a; end 3'b11x: begin t1_2 >>>= f[12:12] &  r0[4]; end -2: begin t1_2 =
 ~^ (& (k >=   3'sh1)); t1_0 =  ! (| k); end default: begin t1_0 >>= f; end endcase begin if (~| (d ? b :  9'd389) -  ('he1 ===  t1_0 |  // y + z
  k)) begin t1_1 =  ~| (r0[11] ^ 
      k) ~^  10; t1_1 <<= t1_0 ^~  b; end else begin t1_0 *= e[2:0] ? $signed(3 *  h[4]) // y + z
  :  g <  s3  ? k[32] :  20; end end end 4'b1?0?: begin t1_2[7:1] =  + (t1_1[29:9] >>  r0); begin if ((h ? f /* x */ :  r0[s3 +: 1] ? b : 8'sh89) >>  9) begin t1_1[26:11] =  f1(d, c[3:2]) ~^  $unsigned(t1_2); end end end default: begin t1_2 =  (g[8:7] ~^  // y + z
  c ? k :  a // y + z
  >>>  g[d[3:0]]) >>  g; end endcase t1_0 =  & s3; end 3'd4: begin begin if (k[36:33]) begin begin if (d) begin t1_0 =  $unsigned(k); end end end else begin t1_2[1:0] =  t1_0 ? g[2] <<<  g[d[3:0]] ==  g :  | a; t1_2[d[1:0] +: 3] =  $signed(h[c +: 4] |  t1_2 ? e[a +: 3] *  g :  h); end end end -2: begin t1_0 <<<= (d[7:7] ? k ~^  3 :  h) ~^  3'd4; case (s3) default: begin t1_1 =  (e[4:1] <=  c[2:2]) <<  0 || 
      c /  5; end 4'd0, 2: begin t1_2 =  k; begin if (~^ e) begin t1_2 =  - (t1_0	<<  6 ===  h); t1_2 =  {b, d} ^  (t1_0 ^  ~ t1_1); end else begin t1_1[9:2] += 9'b111001110; end end end -2: begin t1_2[7] *= ~|  h[15:3]; t1_0 |= g *  (d ? $unsigned(s3) :  ! s3); end endcase end 2: begin t1_2[c[1:0] +: 1] -= & /* x */ s3; t1_1 <<= (f[12:9] ^  r0) >=  ({a, 3'(r0)} <  0); end default: begin t1_1[26:5] >>= r0; end endcase begin if (s3 ===  (8'd247<=  d) %  3'sd2) begin begin if (t1_1[26:7] /* x */ ==  h) begin begin if ((a >>  5) /* x */ -  a) begin t1_2 =  {c}; t1_0 =  t1_2 <<  (f[c +: 1] ||  t1_0); end else begin t1_1 |= t1_0; end end casez (c[1:0]) 2'b11: begin t1_1[29] =  (h[26:1] ^  t1_0 ? d :  t1_1[a +: 2]) ===  (h	^~  t1_0)  >  ~ e[5]; end 2'b00: begin t1_0 =  {4{e}}  >>>  0; t1_0 = d; end -1: begin t1_1[26] =  t1_1[s3 +: 1] >  t1_0; t1_2 =  c; end 2'b0?: begin t1_2 =  s3 |  (d	? b ||  16'd56271
:  +  s3); t1_2 -= ^ c[1:1]; end default ; endcase end else begin t1_2 =
       $unsigned(t1_1) %  // y + z
  3'sd2; end end end end q1 <= 5 ; end
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1112_c2 #(.N(8), .K(-2)) u2 (clk, f[11:5], d[d[7:5]], z2, v2);
  reg [31:0] w3; always_comb begin w3 = b; w3 = {e[d[2:0] +: 3]}; end
  always @(posedge clk) q3 <= w3;
endmodule
