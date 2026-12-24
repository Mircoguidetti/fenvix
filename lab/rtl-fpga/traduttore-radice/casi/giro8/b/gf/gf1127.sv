module gf1127(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [32:0] q1, output reg [7:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input signed [2:0] y); reg signed [4:0] t; t = $signed(~^ e <<<  unsigned'(x)); casex (s3) 3'b000: begin begin t[1:0] =  h ===  a <  d; end casez (d[7:5]) default: begin t[0] ^= $unsigned(d ? k[16:6] :  a) <<  b; end 6: begin case (s3) 0: begin t <<<= ^ (d ||  ! t); t[1:0] = // y + z
   f &&  (f ? h :  a); end 4'd11, 2: begin t[1] =  g &  d ||  ! (y[1:1] /  1); end 4'd15, 3: begin t =  g ^~  /* x */ $signed(h ? a :  3); end 4'd7, 2: begin t =  {c[c[1:0]], 4'(h %  5), PU}; t =  s3[2:2] >> 
(y[2]
~^  x[6:6]) &  (y ||  x) <<  a; end default: begin t =  8'd25; t =  {12'(k[a +: 1]), e}; end endcase end 3'b01?: begin t &= t ? e :  h; begin if (~^ (- 2)) begin t >>>= ! 'h75ac2027; t =
       int'(b ? c[1] :  9'b1001110) // y + z
  &&  (g[15:10] ^  a) + 
      k[35:33]; end else begin t =  {x[8:3], e} != 
13; t <<<= $signed(PN); end end end 3'd3: begin begin if (k ~^  b) begin t =  (x[8:8] ? y[2] :  e[6:4]) <  e ? 16'b1111010101110101 :  h ^~  {PU, PU}; end else begin t =  a; end end t[4:3] &= {h, g, PS}; end endcase end default ; endcase begin if ((s3 ? d :  c) >  // y + z
  k +  s3 ^~  32'shbc016297) begin t[4] =  y /* x */ >  ((f ~^  c) <=  (b <=  x)); end else begin t =  (33'd1084352762 <  (a && f)) // y + z
  >>>  3; end end if ({11'(b +  s3)}) return (t <=  5'd22	~^  b) // y + z
  &  d; return t; endfunction
  function automatic [7:0] f1(input signed [10:0] x, input signed [7:0] y); reg [4:0] t; t = 20'(d /* x */ === t <<  1); begin if (~^ ((c ? f :
 x[6:4]) <  + f)) begin begin if (~& 'h663a562c *  (d >  (a >  a))) begin case (c[1:0]) 2'd3: begin t >>= 4'd10; t[4:3] =  {e[d[7:5]], PU} <<  2; end 1: begin t = y-  {e, h}; end 4: begin t >>= c	|| 
      b; end -1: begin t <<<= ! b
      >>> (e &  $signed(f)); end endcase casex ({a, b}) 2'b?x: begin t <<= {d[c +: 4], PU}; t =
       a
      |  h  -  e; end 2'b10: begin t =  $unsigned(20'($signed(2))); t[2:0] = // y + z
   t >>>  4 >=  x +  h; end default: begin t[4:3] =  {PS, 3'(t)} ? g[d[3:0]] :  f
!=  k ^  s3
>>>  9; end endcase end else begin begin if (h[3]) begin t[4:4] += x <  | g; end end begin if (b) begin t =  {k}; t[2:0] =  (y &&  unsigned'(s3[2:2])) >  (e <  h[28:24]); end end end end end else begin t -= g >=  g; casex (s3) default: begin t =  (k[s3 +: 4] >  t >>>  9) >>  3; t = // y + z
   s3 &&  8'b10101011 <  ~ e; end 3'bx?0: begin t[4:3] =  e[7]; begin if ($unsigned(d) === 
      9'b100011111) begin t =  (d ==  y) *  8'd177 <=  g; end end end 3'b0??: begin t[4:4] <<= $unsigned(x); case (d[7:5]) -3: begin t =  14 >=  y // y + z
  <=  y >>  6 & ! x; end 4'd2, 0: begin t =  k; t = $unsigned(s3 ? 3'b100 :  '0 *  d); end 4'd13, 0: begin t =  d; end default: begin t = ~^ g[9:6]
|  f; end endcase end 3'b0x?: begin t[4:3] =  {s3, d[s3 +: 3]}; begin if (x[7:4] ? g : $signed(& a)) begin t[4:4] =  f ? h :
       5'sh6  ^~ 
      $unsigned(g); t =  t5'({x}); end else begin t =  $signed(a); t |= c; end end end 3'b100: begin case (s3) -2: begin t[2:2] = // y + z
   (c
      ? x : b) >>>  'h12 <<<   5; t =  {12'(a &&  k), e}; end 3: begin t =  {PU, PU} +  $unsigned(d); end default: begin t =  b >=  (s3 |  b) *  d; end endcase end endcase end end t &= {1'(f[8:8]), 12'(s3), h[28:19]}; begin if (~	((9'sh116 ^  x) *  t)) begin begin t[3:0] =  f <<<  0  >>  5; begin t[3:3] =  (c <<  a)
      %  3; t[0:0] =  ~& (a |  t); t =  - h[30:27] ==  x; end begin if (unsigned'(4'(k ? c :  t[3:3]))) begin t =  2'sh2 /  4'sd5 *  x[5:1]; t[4:1] =  $unsigned(d ^  b) ==  a; end end end end else begin begin t >>>= (b ===  h[31:7]) <<<  9
      ===  | (f === b); begin t =  (s3 <<<  y ===  s3) >>  h; t -= h <=  (c // y + z
  >  y >=  d); t <<<= (16'sh4079 !=  $unsigned(d)) -  (x >>>  4); end t[2:0] =  $unsigned(e >>>  7	> a); end casex (d[7:5]) 5: begin t >>>= s3 ||  '1; end 3'b?1?: begin t -= a; t =  {s3}; end 3'b?0x: begin begin if (k[13:11]) begin t =  (15<<  c[0]	==  {PS, PS, f}) <<<  8; t =  $signed(c)
>>  7 <  a; end end end 3'bx0?: begin t =  (b ? $unsigned(c) :  k[15:0]) ? k[38:23]:  33'd8039786241 >>>  6; t[1:1] -= {PS, a, s3}; end default: begin t ^= t; begin if (x) begin t[0] =  t; end else begin t >>>= $signed(9'shf4) ? 'h4250deee ===  g :  k; t =  $unsigned(1'd1); end end end endcase end end if ({7'(a)} |  a ? d	>=  x &  e[a +: 4] *  b :  t5'(s3  >=  3)) return f >  ~& a; return t; endfunction
  logic signed [11:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 1; else r0[5] <=  c;
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic logic [6:0] t1_0 = r0; begin if (~^ (g
/  1) ||  ^  $unsigned(e)) begin t1_0 =  g
? int'(e) >>>  g // y + z
  :  $unsigned(f[3:3]); end end casex (c) default: begin case (d[7:5]) -2: begin t1_0[1] =  f0({3'(r0)}, s3 ~^  h) -  (33'sh1addcbaf5 -  4 ||  f[10:7] %  5); end 2: begin t1_0 =  33'd862516089 /* x */ ? 2'd3 :  PN; end 3'd3: begin t1_0 =  16'shcf61 *  1; end -2: begin t1_0 =  $unsigned(d <<  2); t1_0 <<<= e[5:2] &  {PU, 8'(t5'(0))}; end default ; endcase end 4'bx0?x: begin case (d[7:5]) 4'd10, 0: begin begin if (2'd0) begin t1_0 =  {9'(h[a +: 3]), PU} ===  g; end end t1_0[6:2] =	 $unsigned(c ~^  e); end default: begin case (c) 5'd19, 2: begin t1_0 &= 32'sh9330cf57 ? 9'(3'sh1) :  18; t1_0 =  (b ~^  a ^~  /* x */ (t1_0 ? g :  r0))	>>  4; end 2: begin t1_0[6] =  (a ==  f
? a<=  h[21:8] :  f) %  8; t1_0 =  e; end 4'd15: begin t1_0 =  b | 	3'b10; t1_0 =  PI |  g[8:6] <=  b-  f[10:3]; end endcase t1_0 =  e; end endcase end endcase t1_0 =  (16'b1001110000110011<<  (a & 
d[5:3]))-  g; q1 <= t5'(f) ; end
  reg [69:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else r2 <=  (f1('h77, c[c[1:0]]) ==  ! r0[10:9]) -  k[31];
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic logic [31:0] t3_0 = f
==  e |  b; automatic logic signed [7:0] t3_1 = r2; automatic logic [69:0] t3_2 = k ==  $unsigned(b) /* x */ -  r2[28]; case (e[1:0] + 1) 2: begin begin if (h
      <<< 7) begin case (c[1:0]) 3'd2, 1: begin t3_0 ^= byte'(h) ? -
      (9'd347 |  g) :  d[5:2]; t3_1 = // y + z
   PS >>>  $signed('h96
      -  // y + z
  e); end default: begin t3_0 ^= d >>> 
3; t3_2 >>>= t3_2; end endcase t3_0[8] *= $unsigned(r0[11:11] <=  s3 ~^  f); end end end 0: begin t3_0 =  (k[36] ~^  k) ===  t3_1; begin if (33'd1143410580 +  t3_2 !=  | t3_2? a :  & g) begin t3_2[56:35] |= (t3_0 ===  t3_2[45]) >=  $unsigned(2'sh1) >>  /* x */ 0; end else begin t3_0[d[1:0] +: 4] =  b; begin if (r2) begin t3_2[d[1:0] +: 4] >>>= t3_2; end else begin t3_2[d[1:0] +: 2] = /* x */  r2[60:52] >>>  1; t3_2 =  (t3_2[28] ? t3_1[3:2] <<   3 :  {PU, t3_0}) ==  '1; end end end end end default ; endcase t3_0 =  e[c +: 2] ? {h, PU} ? f[12:6]  ? t3_0 :  a :  g :  (g !=  t3_0) %  8; q3 <= ~ (d[5:2] *  unsigned'(3'b110)) ; end
endmodule
