module gf1074(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [32:0] q1, output reg [7:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [3:0] x, input signed [2:0] y); reg [8:0] t; t = ! d; casex (c[1:0]) 2'b1?: begin t = /* x */  d <<<  (c >>  3); t[4] ^= 'h25fa164c <<<  5; end default ; endcase begin if ((16 <=  18 !=  b)  /  5) begin casez (s3) 3'b?00: begin t[7:7] ^= $signed(e & 	5'd31); t <<= int'(y[1:1]); end 3'd1: begin begin if (h <  (f >=  a) |  (s3[0:0] ===  PU) >=  (s3[1:0] ? s3 :  b)) begin t =  t; end end end 3'b111: begin t ^= e <<<  5; end default ; endcase end else begin casez (c[1:0]) 2'b?0: begin begin if (((h >=  19)	>>  1)  %  1) begin t[8:2] =  k &&  /* x */ t[4:3]; t =  a  -  y[1:1] // y + z
  ==  (c[3:3] ===  e) <  a /  5'd9; end end case (c) default: begin t >>>= y ==  c[3] <=  c[0]; t |= h[g[4:0]]; end 1: begin t[5] =  t[2:1]; end -2: begin t =
       d[5:2] +  a &&  {PS, b, c} >=  k; t =  {f, k[c +: 1], 11'(e)} |  s3 !=  signed'(f[12:8]); end 1: begin t[6:2] |= s3[2:0] | 
e[2]; t >>= unsigned'(s3[0] !=  t ^~  d[7:7]); end 4'd9: begin t[c[1:0] +: 3] =  (f[2:0] ? h :  e) <<  7 |  $signed(k[c +: 2] ? b :  d); t ^= y; end endcase end 2'b1?: begin t += {4{b}}; end default: begin begin if (+ $unsigned(f) &  {PS, a}) begin t =  ~ (d <<<  t[s3 +: 3]) /  8; t[5:1] =  $signed({9'(s3[0:0] <  t), t[s3 +: 3], x}); end else begin t[2] = /* x */  c; end end t =  (c >  e ? x[c[1:0]] *  9 :   8'sh31 &&  y[2]) ? d[4:4] : // y + z
   2'd3; end endcase end end t =  - h >>  // y + z
  (e ||  // y + z
  s3); if (c[2:2] ~^  h[28:11] /  2 <  /* x */ k) return (c <=  b)  *  t // y + z
  ~^  $unsigned(a); return t; endfunction
  function automatic [9:0] f1(input [10:0] x, input [2:0] y); reg [8:0] t; t = 2'd0 /  16; t =  (e[d[7:5]] !=  33'b1100111011010010001110101011111) *  y[2:2] &&  ! c <<  x[c +: 1]; case (c[1:0]) 1: begin begin casez (c) 4'b1?00: begin t[3:3] |= (y
===  e[6:6] ^~ 
9'b110000) // y + z
  &   (a <<<   6 & 
f); end 4'b0??0: begin t[8:8] =  2'd3; end default: begin t =  k; end endcase t =  $signed(a) *  (16 ? b :  b) && 
      b >=  c[2:2]; begin t[c[1:0] +: 3] =  4'(20); t =  (x >>  b) /  3'sd2 ? c :  c[1]; t[c[1:0] +: 4] <<= (g
      ~^  k ^~  (t[8:8] ? 9'she8 :  a)) %  4; end end t[8:8] |= c; end 1: begin t[7:7] >>>= t5'('0) >  g ? 5'b11101 :  y[1:1] <  3'sh1 >=  (e[7:7] || 3'sh5); t[d[1:0] +: 3] <<= e; end -3: begin casez (s3) 1: begin begin if ({7'(9'd418)} !=  a) begin t =  & y; end end t =  - ((b ^~  /* x */ s3) ===  y[0] %  1); end 3'b111: begin casex (c[1:0]) 3'd5, 0: begin t =  a; t[7:3] =  {c, d[3], PS}; end 2'd0: begin t =  (16'sh7899 <<  3 &&  k) ===  4'(x[6:2]); t =  t -  (k ||  9); end 2'd2: begin t =  {k}; t[6:0] =  d ^~  y
/  16; end 2'b01: begin t[7:5] &= (4'sh7 /* x */ !=  (PN !=  b)) >  ! s3; end default ; endcase t *= k[35:27] ^~  5'd24
      ^~  a ^  /* x */ (y ^  h)<   3'd5; end 3'b?0?: begin begin t[8:5] |= b &&  h[g[4:0]]; t <<= a; t[8:3] =
 2'sh0	==  // y + z
  ~ e; end end default: begin t -= signed'(d %  1); begin if ((a ? f[d[2:0] +: 4] // y + z
  ? h[31:31] :  s3  :  g) ~^  b >=  x[6]) begin t[7:6] <<<= y[2:1]; t[5:5] &= a !=  e !=  g <<  b ? g[c +: 2] ===  (b ? f[5:2] :  PS) /* x */ :
       d; end end end endcase end 2: begin t[6] =  + 4'(c); end default: begin t[6] =  signed'(s3); end endcase t =  b; if (& 1'sh0) return y; return t; endfunction
  always @(negedge clk) q0 <= (s3 |  g[14]) &  /* x */ ! e |  k;
  reg [3:0] m1 [0:7]; always @(posedge clk) begin m1[g[10:8]] <= $signed(a <=  s3) &&  g[9]; q1 <= m1[s3] ; end
  reg [2:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1; else r2[2] <=  g <<  3 >>>  b %  2;
  always @(posedge clk) q2 <= r2;
  always @(negedge clk) q3 <= - ((3'd1 // y + z
  ||  c) <<<   1);
endmodule
