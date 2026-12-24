module gf2070(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg [0:0] q1, output reg [63:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [8:0] t; t = {2{d[d[7:5]]}}; begin if (~| // y + z
  b == 
      f[11:9]) begin casez (e[1:0] + 1) 2: begin t[8] >>= h; t =  t[8:7]
      <<  7; end 4: begin t[0] ^= (e /  3'sd2 ^  1'd0) <  17 /  1; begin if ((c &&  s3) >=  g <  h) begin t[7] =  & k[35:24] >>  (h == 	$signed(t)); end else begin t &= + (& k[31:30] <<<  5); end end end 2: begin case (s3) 3'd2: begin t[8:8] =  9 <  f ===  // y + z
  e &  // y + z
  (18	? y // y + z
  :  s3); t[8:5] =  {d, x[8:7], b}; end endcase end default ; endcase begin if ($unsigned(~& c[3:3] %  1)) begin t =  {2'(2'd0)} |  f; t =  x[10:10]; end else begin t[2] =  {PS} ||  f[c +: 2]
<=  d; t[8:7] = // y + z
   g; end end end end t =  ~ (16'sh6734
      /  4) ? a :
 '0; if (e[5:4] | 
x) return $unsigned(f); return t; endfunction
  function automatic signed [9:0] f1(input signed [10:0] x, input signed [2:0] y); reg [4:0] t; t = 'he9; t =  d !=  - $signed(c); t =  h ^  t >>  h
      ? e
:  s3[1:1]; if ($unsigned(t)) return (f[9:2]  /  4'sd5 &  ^ b)
==  8'sh8c; return t; endfunction
  reg signed [30:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else casez (s3) 3'b1?1: begin begin if (a) begin casex (c) 4'b1x??: begin r0 <=  {9'(b), 12'({k[a +: 3], 8'(h), a}), e} ^~  (b /  4	? s3 :  k[28:27]); r0 <=  c >>  8 !=  {2{k}}; end 4'bx1x0: begin r0 <=  a *  ((a ? PU :  s3) <<<  7); r0 <=  a <=  f0(b, g); end default: begin r0 <=  ~&	(32'b1100011001110011100011100110001 >=  b) ? (b !=  8'shd) -  (a <<<  0) :  $signed(e) >=  e >>  5; end endcase r0[23:21] <=  (g
      & b > 
      d)  /  4'sd5; end end end 3'b0?0: begin r0 <= /* x */  (e ^~  c ? c[2:2] <<< 
0
      :  $unsigned(k)) ? PN /* x */ :  e; begin if ('h1c65572a <=  (~| s3[2:2] &&  g >>>  0)) begin begin if ((c /  3 ? | c :  c ? a :  c) %  3'sd2) begin r0 <=  ((k
<< 
2) +  (k ^  s3[2])) % 
8; r0[10] <=  (b ^  'h728c33e9 <<<  9)  >>  (7 &&  ~|b); end else begin r0 <=  3'd0; r0[1] <=  {8'(s3), k[c +: 1], 7'(a)} !=  (t5'(f[4:3]) ==  (c ^~   e[6])); end end r0[9] <=   9'(e -  s3) ===  (h[c +: 4]  ==   e); end else begin r0 <= // y + z
   ^ (! s3); end end end default: begin begin if (- (f <<  a)) begin case (d[7:5]) 0: begin r0 <=  a; end 4'd12, 0: begin r0[d[1:0] +: 4] <=
 {PS, g, c}; end default ; endcase r0 <=  f; end end end endcase
  always @(posedge clk) q0 <= r0;
  always @(negedge clk) q1 <= f1(3, b) * s3 >>> 	e[s3 +: 3];
  always @(posedge clk) begin : b2 automatic logic [47:0] t2_0 = f; automatic logic [47:0] t2_1 = h == 
d |  t5'(b); automatic int t2_2 = (k[36] < b) * 
      f[5] &&  (r0 ? g :  k[c +: 3]); t2_0 =  f[11] |  3'd7; begin t2_2 = 4'(t2_0 <<  4); case (e[1:0] + 1) default: begin case (d[7:5]) 4'd10, 3: begin t2_0[39:34] =  t2_1; end -3: begin t2_1 =   t2_2[23] +  (g <<<  k[d[2:0] +: 3]); t2_2[31:28] =  t2_1[a +: 3] ? int'(t2_2 -  t2_1[46]) :  s3  *  k; end 1: begin t2_0[d[1:0] +: 4] <<= s3 >>  9; end 1: begin t2_1 *= h
      |  h; end default: begin t2_0[45] =  h; end endcase end 3: begin t2_1 =  ({PS, PU} ? t2_0 :
       c) >> 	6; end 1: begin case (s3) 3'd2: begin t2_2[21:19] =  f0(f, t2_1[44] &&  s3); t2_0[33:9] =  a ? a <<  9 ? 8 :  s3 :  k >=  s3 ~^  r0[28:6] !=  d; end 3'd6: begin t2_1 <<= $unsigned(6); end default ; endcase end endcase end q2 <= {k, 9'(s3 ===  (d ||  k))} ; end
  always @(negedge clk) q3 <= ~^ signed'(c[c[1:0]] ===  e);
endmodule
