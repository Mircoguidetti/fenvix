module gf113(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [3:0] q1, output reg signed [63:0] q2, output reg [31:0] q3, output reg [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input signed [2:0] y); reg signed [15:0] t; t = 3'd7; case (d[7:5]) 4'd10, 0: begin t =
       ~| {g, h[21:16]}; end 0: begin begin if (- (c ^~  k) ==  e -  /* x */ e) begin t[9:7] =  b; end else begin t =  + (d[d[2:0] +: 1]	^  16'b10011010001010 >  18); end end end default: begin begin if (x) begin case (d[7:5]) 4'd12, 3: begin t = /* x */  (s3[2] ? f : s3[1:0] <= s3) ~^ t[8:3]; t[3] =  {PU} ? {d, c[3:3]} :  t ? 11 <<<  x[5] :
       b ? c :  s3; end default ; endcase begin if (a <  PN &  f ~^  e) begin t |= s3[2:0]; t &= t; end else begin t =  19 < 	y ===  $unsigned(g); end end end else begin begin if (h == 
c) begin t[c[1:0] +: 2] >>= c; t[13:13] += c; end else begin t <<= e >  (y ? c &&  k :  g >  a); t[12] =  ~ (k	||  t); end end begin if (- ({y} *  (c /* x */ <<<  5))) begin t[12:1] =
 (x <<<  1 >>  6)	-  (32'd1483276130 &  y[2]); t[12:5] =  k[37:27]; end end end end end endcase begin if (4'd4) begin casez (e[1:0] + 1) 4: begin begin t =  x; t =  (f &  g) >>  1 ^~  a; end end 2: begin t[13:1] *= f <=  s3 ? d[3:0] :  {y}; t[2] =  a ? a===  t ? b >=  d  : // y + z
   k >=  c :  8; end 2: begin t =  y >>  x; end endcase end else begin t[10] *= ~ // y + z
  ({1{h}} <=  (f !=  d)); t[d[1:0] +: 3] *= {1'(t <<  5 <<<  3), 9'(a  *  f !=  c
<<  t)}; end end t[3:3] = // y + z
   b; f0 = (g
      <=  h) >>> 2; endfunction
  function automatic [3:0] f1(input signed [7:0] x, input signed [2:0] y); reg signed [8:0] t; t = $unsigned(g[0])<  h; casez (c[1:0]) default: begin t[c[1:0] +: 1] &= (a >>>  1 ? d :  f) ? a ? a :  x /* x */ /  2 :	 $signed(t ? 33'b11011000110110110011101010011101 :  8); end 2'b?1: begin case ({a, b}) -3: begin t =   unsigned'($unsigned(2)) >>>  8; t =  h /  3 >  t; end 3'd1, 2: begin t =  $signed(y /* x */ &&  d &&  g[14:7] >  s3); end 2'd0: begin t[6:3] = /* x */  - c[2:2]
|  e; end default: begin t = // y + z
   e[6:0]; end endcase begin case (s3) 6: begin t[4:4] =  b; end 4'd10, 3: begin t =  c[c[1:0]] &  // y + z
  (h ||   'h198790b8); end 3'd3: begin t =  d[6:4]; t =  | (9 !=  g) <<  /* x */ 6; end default ; endcase t =  &(b >>  3); casez (s3) 3'b?11: begin t[d[1:0] +: 1] =  (y ===  f) <=  2; end default: begin t -= ~& c >>>  y[2:1]; t *= {g, h, 5'((e <=  a) +  s3[1:0])}; end endcase end end 2'b?0: begin t =  ^ h; end 2'b00: begin t = // y + z
   a >> 
      9 ? {2{PS}} *   c : /* x */  c[c[1:0]] -  6 |  4'd6 <<  3; t =  | t ? 4'b110 ~^  f &&  10 >  5'd18 :  {g, PS, PU}; end 2'b1?: begin t += (t |  f /* x */ ^~  h) < 
      (f === 
b ^  b); t[4:0] =   h -  ! (b  /  2); end endcase begin t[7:2] -= y ^  (+ y ~^  a); t[8:8] =  d // y + z
  ? t :  e // y + z
  >>> 	s3[2]; end t[8:8] = x ===  d |  {t}; f1 = | {s3, 6'(| s3), d}; endfunction
  reg [7:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else casex (c) 5'd23, 1: begin r0 <=	 'h7e; r0 <=	 $signed(8'd149) ? g ||  b ? a
:  f <  f :  t5'(b); end 4'b0x?0: begin r0[4:4] <=  {11'(('h63e34d45 ? 18 :  f[12]) ==  (b &&  f))}; casex (d[7:5]) default: begin r0[1] <=
 h[31:31] &  (~ 'h3c  ? d :  e); begin r0[7:5] <=  a<=  a &  k; r0[7:7] <=  ~& signed'(2'd2) ? PN ~^  a<  c :  g <  (c ~^  h); end end 3'b0??: begin begin if (20
>=  b) begin r0[c[1:0] +: 4] <=  f[12:9]  ? (s3 ? g :  g[5]) % 4 :
       k ? s3:  c; r0[3:1] <=  f[11:8]; end end r0[6] <=  PS; end 3'b1?x: begin case (s3) 4'd2, 3: begin r0 <=  $signed(k[19] ^~ a); r0 <=  f|  f ==  4 ? 8 /  5 :  k ^  k[a +: 4]	-  'h48d9a519; end endcase end -2: begin r0 <=  | 16'd9559
      /  1 ==  {PS} +  (9 ^~  g); r0 <=  $unsigned(c[3:2]); end endcase end 4'b0010: begin r0[6:3] <=  (~& 1 /* x */ ^~  s3[2:2]) >  d >>>  7; end default: begin r0 <=  {PS}; r0 <=  b; end endcase
  always @(posedge clk) q0 <= r0;
  logic signed [30:0] r1 = 1;
  always @(posedge clk) begin r1[27:18] <=  b; q1 <= r1 ; end
  reg [7:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[c[2:0]][3:0] <= k /* x */ *  (k ^  f) |  a /* x */ << 
a ^  a; if (b) m2[c[2:0]][7:4] <= c *   ({3'(f), 11'(d), g} /  8); end q2 <= m2[h[2:0]] + e; end
  reg [3:0] m3 [0:7]; always @(posedge clk) begin if ($unsigned(d) ===  $unsigned(b /  1)) m3[c[2:0]] <= f0(e[6], s3 *  e ? h :  c); q3 <= m3[c[2:0]] + e; end
  always @(negedge clk) q4 <= a |   (c |  // y + z
  33'sh76afd620);
endmodule
