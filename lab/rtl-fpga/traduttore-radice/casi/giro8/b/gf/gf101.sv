module gf101(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [7:0] q1, output reg [7:0] q2, output [31:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [69:0] w0; always @* begin w0 = c[1:1] <<<  3 ? s3 >=  2'sh3 :  a; w0[d[1:0] +: 4] =  PI; w0 =
 (14 ~^  g !=  b) %  3'sd2; end
  always @(posedge clk) q0 <= w0;
  logic [47:0] w1; always @* begin w1 = d[d[7:5]] >>>  8 ==  b &&  w0[41:15]; case (c[1:0]) -2: begin w1[45:45] =  k ===  & {k}; end -3: begin w1 ^= (d <<  h[31:22]) -  ^ k[26:1] &&  (k ? w0[33:32] ^  w1 :  w0); w1[34:15] =  c[2:2] !=  w1[33] <<  8 ===  (w1 ? s3[1] ~^  5'd31
      :  {1{10'(k)}}); end 3'd5, 0: begin case (c) 6: begin case (s3) 1: begin w1 <<<= a; w1 += int'(f); end 3'd2: begin w1[31:20] =  g[15:13]; end 3'd3: begin w1 =  d; w1[37:15] += h; end default: begin w1 =  (h >=  s3) >>>  1 >>>  7; w1[2] =  w0 <=  f ^  f; end endcase casez (s3) 3'd7: begin w1[33:29] =
       13 ^  s3 &  'h21; end 3'b?01: begin w1 =  w1 ? k ? k // y + z
  ? s3 :  b :  g ? 33'd3886977298 :  e :  (c ? f[12]
:  5) ? 3'sh5 :  w0 <=  e; end default: begin w1[39:14] =  $signed(g) ? g :
 {5'(c), s3, 4'(c[3])}; w1 =  ((h ? PU : // y + z
   w0) &&  (g ? f :
       g[9:6])) *  /* x */ ($unsigned(w0) ^ 
d[s3 +: 2]); end endcase end 5'd17, 2: begin begin w1 =  s3; w1 =  (PU <=  h) %  /* x */ 1; w1[23:0] =  b; end w1[47:18] =  f[6:1]; end 3: begin w1 &= h &&  d <=  unsigned'(f); end 4'd5: begin w1[8:7] =  (b ^~  f) +  b >>  5; end default: begin w1 =  f || 	& // y + z
  4'(10); w1 =  - d[5:2]  ===  s3; end endcase end default: begin w1[31:26] =  h >>>  7 ^ 
      d; end endcase end
  always @(posedge clk) q1 <= w1;
  always @(posedge clk) begin : b2 automatic logic signed [15:0] t2_0 = f%  1 // y + z
  >>>  9; automatic logic [15:0] t2_1 = ~& (e? d  ^~  w0 : /* x */  s3); automatic logic [3:0] t2_2 = f; begin case (c) -1: begin t2_2[2] =  t2_1 ===  9'(w0 /* x */ ||  t2_1[11:0]); end 4'd8: begin t2_1 =   - (~& (d >>>  3)); t2_1[14:11] =  (w0 // y + z
  +  k ||  t2_2) >  (1'd0 ===  t2_0 <<  b); end 5'd21, 2: begin t2_0 =  {g[13]}; end 0: begin begin t2_2 =  ! (PS <<<  9); t2_2 |= ~^ t2_1; t2_1 =  3	<<<  s3 %  8; end begin if (a |  {t2_0[9:1]} *  h[g[4:0]]) begin t2_1[14:2] =  (g ? w0 :  c) <<< 
7 ^~  {PU, a}; end end end default: begin t2_0 =  t2_1; end endcase end begin if (w0 +  ((s3	? f :  g[15:2])  ? - k : a  >>  h)) begin t2_0 =	 w0; end else begin t2_2[3:3] ^= (t2_2 >>  /* x */ 0) %  16; begin if (^ 'h5 <<  (w0 >  f) ? b :  t2_2 *  6 ^~  int'(h)) begin case (e[1:0] + 1) 2: begin t2_1 =
 h[3] <   t2_2; end 1: begin t2_0[c[1:0] +: 4] >>>= w0 >=  h; t2_2 =  t2_2 *  b; end default ; endcase end end end end q2 <= {d, g} ; end
  wire [19:0] w3 = c;
  assign q3 = w0[37:5] <=  (a |  w1[s3 +: 3]) ^  /* x */ b;
  always @(posedge clk) begin : b4 automatic logic [6:0] t4_0 = h[20:4] ^~  g[c] ? {12'({1'(12)}), s3[2:2]} :  e ~^  ^ h[27:13]; automatic logic signed [69:0] t4_1 = w0[0]	%  16 ^~   ^ 8'sh31; automatic logic [2:0] t4_2 = (3'sh7 ? w1 |  b :  g^~ 	k[35]) ^ 
      ^
(w3 ===  w3[17:2]); begin if ($signed(f *  a)
>=  (c[0:0]
      <   d)) begin t4_0 =  $signed(c[1] != 
(t4_0[5] &  w3)); end else begin t4_0 =  ~| (t4_1[44:29] ===  g); t4_0 =  b +  32'b1011100001101100001001010111001; end end t4_1 >>>= ~^ (w1[34:25] *  h); begin casez (c[1:0]) 2'b11: begin casex (c[1:0]) 2'd1: begin t4_0[6:4] *= {1{1'(w0)}} <<  8; end 2'b10: begin t4_1[57] =  (8'd163 + c ===  f) <<<  // y + z
  9; t4_0 -= (c[c[1:0]] <=  (b!=  d)) %  4'sd5; end 2'b01: begin t4_2 =  +(9'd500 *  (w0 /  3'sd2)); end default: begin t4_1 ^= t4_0 &&  c; t4_0 =  {PU, g[d[3:0]], 6'(w0)} <<<  4; end endcase casez (c[1:0]) 2'b??: begin t4_1 >>= +
$unsigned(t4_1) /* x */ &  $unsigned({1{h}}); end default ; endcase end default: begin case (c) -2: begin t4_1 =  (a -   t4_0[1:0] &&  - k) ~^  (h ^~  32'sh62c48c89) *  (1'sh0 >> 0); t4_0[4:1] =  3'd2 >>>  1 ^~ 	w0 %  4'sd5; end endcase end endcase t4_2[2:0] =  t4_1; end q4 <= {4'(a +  5'b10 /* x */ >  t4_2[2])} ; end
endmodule
