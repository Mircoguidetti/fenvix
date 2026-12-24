module gf1089(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [32:0] q1, output reg [32:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [7:0] x, input [7:0] y); reg signed [4:0] t; t = (g >  t -  h) /* x */ *  e; t =  d ===  d[6:2]; if (k[37:36]) return g[15:12] ^  c; return t; endfunction
  logic [3:0] r0 = 1;
  always @(posedge clk) begin begin if ({f, b}) begin case (s3) 4'd14, 0: begin r0[2:2] <=  (('0 // y + z
  ? s3[1:0] :  s3) &&  $unsigned(c)) ~^  c ==  e[a +: 3]; r0[1:0] <=	 $unsigned(a); end 3'd6: begin casez (c[1:0]) 2'b11: begin r0 <=  f0(a, b) +  (s3[1:1] ===  c); r0 <=   h != 
g[15:6]
      &  c ? {PU} :  b; end 2'b01: begin r0 <= // y + z
   (e
      >  (c[3]  ^~  g)) >>> (a ? ^ 2'sh0 :  h); end 3'd4, 2: begin r0 <=  ~| h[26:15] != 	$signed(a) ? f :  s3 ==  k ||  33'shda88f43d; r0 <=  k == 
      (c[3:3] >  c ^~  f
      -  '1); end default ; endcase r0 <=  {f}; end -2: begin r0 <= // y + z
   a &&  d; end 4'd4, 2: begin case ({a, b}) 3'd4, 2: begin r0 <=  ~| '1 >=  f[1:1]*  {PS, PU}; r0[3:2] <=  g ||  ((f[12:11] ? c[2:1] : g) ? c[2:2] :  k < 
      c); end 3'd6, 2: begin r0[2] <=  f0(e <  d >=  32'd3551683459 -  k, f0(h, f[10:4] !=  h)); end default: begin r0 <=  e; end endcase end default: begin begin r0 <=  a; r0[1] <=  {a}; end end endcase r0 <=  - 5'd11 // y + z
  !=  'h73; end else begin case (e[1:0] + 1) 0: begin r0 <= // y + z
   ($unsigned(b) <  33'd6833258217) -  (a <  d[3:2]); end 0: begin r0 <=  ! g[13:2]; r0[3:1] <=  {PS, f[3:2], s3[2:2]}; end 2: begin begin if (a ? g >  (g ^~  h) :  s3[1] <<  8 &&  f) begin r0[1:1] <=
 & /* x */ (+  g[3]) <  // y + z
  s3; r0 <=  (b >  b) >>>  // y + z
  ! k ? g ^  f :  h; end else begin r0[1] <=  ~&	(d[6:6] >>  2 ? d &  b :  f <  s3); r0 <=  3'sh4 >=  0; end end r0 <=  a; end 0: begin begin if ({a}) begin r0 <= /* x */  (f &&  1'd0) /   3'sd2 <<  6; end else begin r0[1:0] <=  & $signed(b); r0 <= ~^	e /  3; end end r0 <=  {PS}; end default: begin begin if (d) begin r0 <=  $unsigned(f[12:7]) ? 5 :  g >>  8; end else begin r0 <=  (g &  k[16:10]) >>>  e[5:3] <<  9; r0 <=  (f ||  s3 /  5'd9) |  d; end end casez (c[1:0]) 2'b11: begin r0 <=  $unsigned({e, g}); r0[3:2] <=  16'd8746 *  k; end 0: begin r0 <=  h; r0 <=  k; end 2'd3: begin r0 <=	 f[c +: 4] *  g; end default: begin r0 <=  11 ^~  e[s3] <  c ||  d | 
k; end endcase end endcase r0 <=  {PU, s3} <=  (a <  $unsigned(32'b10000010001101111101111100110101)); end end q0 <= r0 ; end
  shortint w1; always_comb begin w1 = ~^ ((h[g[4:0]] |  c) >>>  4); begin if (r0 <<<  1) begin casez (c) 4'b0?10: begin w1 <<= $signed(k) ? 2'sh1 :  k; begin if (4 <<  ~ {4'(h), f}) begin w1[10:10] =  | // y + z
  (~| 5'sh7) <  // y + z
  f[d[2:0] +: 2]; end end end 4'b???1: begin begin if (!  (g <=  $signed(h))) begin w1 =  (c
>>>  5 ^  PN &  14) <=  (d ? s3 :  'h1) >>>  9; w1 =  ! g ? 13 *  // y + z
  d  >>>  4 :  d; end end end 4'b?0?1: begin w1 = // y + z
   (a >=  c |  c) ===  // y + z
  + (e ? a :  k); w1 =  $unsigned(r0) !=  r0; end default: begin casex (d[7:5]) -1: begin w1[11:4] =  ~^
(PN &&  k); end 4'd12, 2: begin w1 =  - (f |  & c); end 3: begin w1[9:1] -= s3; w1 *= b; end default: begin w1[c[1:0] +: 1] =  e[2:2] ===  b; w1 =  |
(k	&&  (33'sh12ebfde99 &&  d[7:6])); end endcase end endcase end end end
  always @(posedge clk) q1 <= w1;
  byte unsigned r2;
  always @(posedge clk) begin r2[7:7] <=  +	(f ? w1[s3 +: 3] :	 8'd249) <<  9; q2 <= r2 ; end
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = 8'sh12 +  r0[c[1:0]] <<  ((a ? b :  w1) >>  8); t3_0[6:6] = /* x */  $unsigned(a /  3'sd2) >  t3_0; casez (d[7:5]) 3'b011: begin begin if ($signed(f0(d, a))) begin t3_0 =
 a %  3; casez (d[7:5]) 3'b???: begin t3_0 += (c ^  s3)	>> 
      (r2[7:2] >  PS) ||   ! k &&  k; t3_0 =  4'd9* 
      (f[12:10]  +  r2); end default: begin t3_0 =  $signed(r0); t3_0[7:1] &= s3; end endcase end else begin t3_0 =  4'(w1); begin if (d >>>   (g &  d ? d :  s3[2:1])) begin t3_0[4] =  (k // y + z
  <<  e) +  d; end end end end end endcase q3 <= (d !=  w1) -  (t3_0 -  (g
? h :  r0)) ; end
endmodule
