module gf1059(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [63:0] q1, output reg signed [0:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [10:0] x, input [7:0] y); reg signed [4:0] t; t = g ? h[30:9] :  d; begin if (4) begin begin if (y) begin begin if (! $unsigned(k)) begin t ^= f; end else begin t -= {5'((c ? s3 : /* x */  'h6ae0e118) *  f), 9'(PU ===  (a ^  t)), PU}; t[3:0] =  1'd1 ? d :  s3; end end t ^= b; end else begin t <<<= (d ===  c ? 33'd3625285191 %  8 :  'h246ff349) ^  x[a +: 3]; end end case (s3) default ; 0: begin case (c) 5'd29, 1: begin t =  ($unsigned(x) <  4'd9 * y) >>>  5; end default: begin t =  (t <=  k[c +: 1]) >>>  0; t[3:2] =  h; end endcase t[4:0] =  (4	^  {PS}) &  b	-  (x !=  h); end 3'd4: begin begin if (+ s3[2:0]) begin t[3:2] =
 signed'(x >>  4)&  4'b0 <=  f; end end begin t ^= d %  5'd9; end end endcase end else begin t |= ^ (t[1:0] ? e |  a :  k); begin if (- k) begin begin t =  (5 ? e :  x) /* x */ ? f
      ==  f :  $unsigned(PN); t =  {2{7'(h  ||  c[c[1:0]])}} >  t5'(k -  t[1]); t[2:1] =  k /  4; end casez (e[1:0] + 1) 3: begin t = unsigned'(e[2:1]) // y + z
  ^ {PU, a, a} ^~  (f[9:9] |  d); end 2: begin t[4] <<= d[4] %  5'd9; end endcase end else begin begin if ((g <  // y + z
  k[11:2]) >>>  4) begin t |= ~& d >>  9; end end t =  f <<  9 >  k; end end end end f0 = {y}; endfunction
  logic [3:0] r0 = 1;
  always @(posedge clk) begin begin if ((s3 ? k :  'h0) /* x */ <  {s3[2:2], PU} <<<  9) begin begin if ((d[d[7:5]] >=  h) % 
7 ==  13 %  3'sd2) begin begin if (~^ c[c[1:0]] <<  9) begin r0 <=  g >=  2; r0 <=  ! (k[c +: 1] &&  a) <=  (e >>>   9 >=  (11 /* x */ &  g)); end else begin r0 <=  a; r0[3:3] <=  s3 &  (g // y + z
  ^  9'd433) <  // y + z
  f[5:1]; end end end else begin casex ({a, b}) 2'bx0: begin r0[3] <=
       {PS}; r0 <=  s3; end 2'b?0: begin r0 <=  k; r0 <=
       (a ||  f) ===  - (s3 |  b); end 2'b1x: begin r0 <=  b ^~  (4'd11 ? f :  a)
      >  b; end endcase r0 <=  (d  ? $unsigned(b) :  k) *  c; end end begin if ((c[1:1] ~^  k) <=  d >  (k ===  9'd500)) begin case ({a, b}) 3'd7, 1: begin r0 <=  (e ==  /* x */ b !=  k) >= 	b; r0[2:2] <=
 b; end 2'd0: begin r0[2:0] <=  h; end -3: begin r0 <= /* x */  32'd2155690885 <<  0; end default: begin r0 <=  ~^ c ? 9'(PI) :  b; r0 <=
       $signed(+ {1{s3}}); end endcase end else begin r0 <=  ^ d &&  f <<<  9; r0 <=  32'd2351389382 ? s3 ~^ 
      a :  e; end end end end q0 <= r0 + 1; end
  reg signed [7:0] m1 [0:7]; always @(posedge clk) begin m1[c[2:0]][3:0] <= {b} <<  6 != 	| k; q1 <= m1[c[2:0]] >>> 1; end
  reg [0:0] r2;
  always @(posedge clk) begin r2 <=  f0(f0(d, signed'(h)), f0(e, h[25:16]) |  s3); q2 <= r2 + 1; end
  always @(posedge clk) begin : b3 automatic t5 t3_0 = r0 <<<  0 // y + z
  ||  b ==  {PS, h[d[2:0] +: 1]}; automatic logic signed [3:0] t3_1 = f; casex (e[1:0] + 1) 3: begin t3_0 =  ((a ? 'h20ba7cbb :  c) ? t3_1 :  '1 <<  4) <  ((r2 ^  f) &  s3); end 2: begin begin if (s3) begin begin if (h[4] ^~  a ===  b) begin t3_1 += (f[9:5] ^  s3) *  g; t3_1 =  {d, 10'(& c[0]), 7'(d[4:2] >>>  r0)} !=  (b ? d[7:3] :  h) <  ! r0[c[1:0]]; end else begin t3_0 *= ~&  16; end end end end t3_1[1:1] =  t3_0 -  /* x */ a >=  d[5:4] ? (f >>>  5) %  2 /* x */ :  r0 %  1; end 0: begin t3_0 &= (k ? s3 :  4'b1101 <  t3_1[2:0]) === 
      s3; end 1: begin t3_1 ^= (h &  a ? r0 :  h <<  0) ? 'h7 /* x */ :  t3_0 ? {r0, h}
      :  b -  c[1:1]; casez (c) 4'b00??: begin t3_1 =  t3_1[2:1]; end 4'b0001: begin t3_0 =
 g; end 5'd1, 0: begin case (d[7:5]) -1: begin t3_0[4:4] |= r0 >>>  7; end 0: begin t3_1 =  ! a%  4'sd5 ^~  /* x */ {2{r2}} ===  ~& 13; end default: begin t3_0 =  {4{4'(c)}}; t3_1 =  $signed(s3 -  t3_1) <  r2; end endcase begin if (~^ ((r2 ||  a) %  4)) begin t3_1[3:3] =  a
      +  b -  (g	? t3_1 :
       h); t3_0 =  int'({b}); end else begin t3_0 >>>= r2; end end end default: begin begin if (r0) begin t3_0[1:0] =	 16'd46097 >>>  5; t3_1[3:2] -= d	!= 
((t3_1 ^~  8'b1100010) ===  $signed(k[37:22])); end end t3_0[4:1] =  (b ^  8'd124 ? g :  s3 /  5'd9) >>  2'sh1 /  5'd9 +  {PS, k, PS}; end endcase end default: begin casex (s3) 3'b1??: begin begin if (+ (k[29:17] !=  unsigned'(b))) begin t3_1 &= d[6:3]; end else begin t3_0 =  {b, t3_1} -   (e[7:5] ? t3_1[3:3] :  k[a +: 2]); end end end 3'b0?0: begin t3_0 ^= b ? (g[4:4] ? b :  r0)
>>>  9 :  b; end 3'b001: begin casez (c) 4'b1?1?: begin t3_0 =
 b %  4; end 5'd29, 0: begin t3_0 =   h[29:27] ==  (3 && 
f[7] ||  {PU}); t3_1 =  a; end default: begin t3_0 =  (c |  f) -  ((f[10] &&  g)
      ^~  6 >>  r0); end endcase end default: begin casez ({a, b}) 2'b?1: begin t3_1 =  (r2 ? f	:  f[6]) -  (t3_1[2:2] ? r2 |  // y + z
  k:  t3_0); end 2'b?1: begin t3_1[1:1] += ((d[0]!=  a) <=  g[14] >>  6) >>  9; t3_0 = /* x */  $signed($signed(18)); end 2'b??: begin t3_0 = /* x */  g[14:14] +  $signed(k) |  t3_0 >>> 	3; end default: begin t3_1 = /* x */  t3_0 ||  (r0[3:3] ||  c); end endcase t3_1 -= unsigned'(c[3:3]) ? 32'd2797999638 +  a >  '1:  r2; end endcase end endcase t3_0[3:3] =  {4'(h), t3_1}; q3 <= (h[29:3] ? h[28:28] :  33'b111101111001110110101010010001110) > t3_1 ? a ? k % 
2 :  h[31] // y + z
  :  (16 ^  8) /  2 ; end
endmodule
