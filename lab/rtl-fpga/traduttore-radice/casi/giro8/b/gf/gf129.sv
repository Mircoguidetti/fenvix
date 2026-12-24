module gf129(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [3:0] q1, output reg [7:0] q2, output reg signed [7:0] q3, output reg [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input [7:0] y); reg [15:0] t; t = $signed(8'd255); begin if (e <<  6 ? a ? b :  {k}
:  y * 	e[6:0] -  (s3
      &&  s3)) begin begin if (b ||  // y + z
  | (a >> 
      t[14:7])) begin t =  9'(b) >=  (d <=  t) ^~  b; begin if (s3) begin t =  (s3 !=  x >>>  c) >>>  7; end else begin t =  t; end end end else begin begin if (a) begin t[13] =
 a &  a / 
4 ? + (^ h):  (x <=  16'b101000110101101) %  4; end else begin t[15:8] =  (d[5:2] ||  x ? a :  $unsigned(k)) <<<  (16'b10010101000100 <<<  3); t[5:4] =  k[s3 +: 1]  ^  ~^
      s3
+  ~& x; end end t[7:7] =  33'b110011001011011101011111000100101 +  32'b1011111011111000001000101000101 >=  y[c[2:0]]; end end end end begin if ({e, 8'(t), 5'(a ||  a)}
==  (3
~^  16'shf309)) begin case (c) 4'd3: begin t *= d[s3 +: 3] <<<  8; end 1: begin casex (c[1:0]) 2'b11: begin t[c[1:0] +: 1] =  ((e[4] ? b :  f) &  f) <= 
      $signed(g !=  // y + z
  h); t =  (^1 !=  e) <<<  4'(a); end 2'b01: begin t[11:5] =  c[2:2] >  (h ~^  x) ==  {PS}; t =	 8'd17 >>>  9 ? f[a +: 3]
      <  (c ===  f) :  ('h16 ? h
:  s3) +  // y + z
  (x <  g[6]); end endcase t >>= {f[11:11]}; end default: begin begin if (~& t !=  ^ 18 &&  32'shff049148) begin t[d[1:0] +: 2] =  ({PU, x, 2'(x)} ? x :  x[3:2]) >>  1; t =  signed'(h[g[4:0]])
+  - e; end else begin t[15:15] =  $signed(~| h[15]); end end end endcase end else begin t <<<= int'(g[13:12]); begin if (a) begin case (e[1:0] + 1) 2: begin t =  ^ (^ b ==  h // y + z
  >  g[15:2]); t =  x; end 4: begin t[9:8] ^= e ^  ~^ g[13:1]; t[15:15] =  y ^~  c; end 4: begin t >>>= | g; end 0: begin t >>= ~| t; t =  d[c[2:0]]; end endcase end else begin t &= d  &  c !=  a >>  8; end end end end if (x) return (s3 >> d ? k ~^  x :  5'b11) /* x */ -  (y[6:6] ? d
      :  k /* x */ ===  '1); return t; endfunction
  always @(negedge clk) q0 <= ~| k;
  reg signed [11:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else begin if (g ? e |  k ? h >>  9 :  g :  a -  (5'd22 ^  12)) begin begin if (s3) begin begin if (PN
|  c < 
b) begin r1[3] <=  & c[3:3] ||  a  ==  (b ? k :  e); r1[11] <=  ~& (b *  h[23:16]); end end r1 <=  s3; end else begin begin if (f0($signed(b), signed'(+ g))) begin r1 <=  d[c[2:0]]; end end end end end else begin case ({a, b}) 3'd7, 2: begin begin if (c ? (k  &&  c) +  c :  9'(b) /  4) begin r1 <=  ~ (+ PN); r1 <=  g ==  /* x */ h[27:14] *  g[15:12] ==  $signed('h96); end end end 2'd2: begin begin if (d[6:6] ^~  h[23]) begin r1[c[1:0] +: 4] <=  ! $unsigned(d[s3]); r1 <=  9'b11101110 *  (h[29:29] <  g[10:7]) >  (k[24:7] <=  signed'(s3)); end else begin r1[10:5] <=  f0(+
      'h9c <=  b, g); end end end default: begin r1 <=  9 %  16; case ({a, b}) 1: begin r1 <=  s3; end 3'd0, 2: begin r1 <=  | (d // y + z
  &&  4'd11  >=  s3[0:0]); r1 <=  $unsigned(g[c]) >=  (a&&  20) // y + z
  ? ^ (6 ? a :  s3) :  a; end default: begin r1 <=
       s3 ^  {k, PU} >=  (k !=  PU); end endcase end endcase begin r1 <=  f0({e, f, PU}, s3) |  a ^~  f ===  f[11:6]; end end end
  always @(posedge clk) q1 <= r1;
  reg [2:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else case (c[1:0]) 5: begin begin if (d  *  8'sh22 /* x */ !=  k >=  '0 !=  $unsigned(c[3])) begin begin if (4 <=  e) begin r2 <=  b ^  c; end else begin r2[2:2] <=  (r1 &&  e) >>>  7; end end end else begin r2[1:1] <=  ~^ b ~^  {a, b, f} // y + z
  <<< 	2; begin if (b) begin r2 <=  ~& (c[c[1:0]]
*  11) <<  g[14:13]; end else begin r2 <=  e[6:0] |  - (h[26:0] |  s3); r2 <=  ~^ ($signed(d[c[2:0]]) <<<  3); end end end end end 3'd7, 3: begin begin if (f) begin casex (s3) default: begin r2 <=  {a, s3}; end 3'b1x0: begin r2 <=  s3; r2[2:1] <=	 r1 >=  17 %  3; end 4'd0, 2: begin r2 <=  {12'(s3 -  d[c +: 3])} +  ~& {PU, r1}; r2 <=  b >>  a | 
      s3 ~^ 
h; end endcase end end end 6: begin begin if ((b <<<  0 >>>  // y + z
  7)
      *  t5'(s3)) begin r2[1:1] <=  g ===  s3; end else begin r2 <=  (a /* x */ |  d) +  (a >=  8'sha6)  >=  b; begin if ($signed(r1[c +: 4])) begin r2 <=  k // y + z
  & 	a; end else begin r2 <=  e[6:6]  ^ 	~| b ? r1 :  e; r2[2:1] <=  a |  a; end end end end end endcase
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic logic [30:0] t3_0 = e; case (c[1:0]) 1: begin t3_0[12] = {g, 7'(~| r1), k} >  t3_0; end 3'd1, 1: begin t3_0 &= ~ (d[d[7:5]] ^  d) ||  PU; end default ; endcase case ({a, b}) 3'd6, 2: begin casez (e[1:0] + 1) 2: begin t3_0 += a >>> 
3; end 4: begin begin if (a >= 
(f ==  9'shc8)) begin t3_0 <<<= {4{e}} >>>  1; t3_0 =
 (a ? 5'b1000 ==  5 :  r1[11:11]) ===  (r2 ||  PI); end else begin t3_0[c[1:0] +: 1] = /* x */  $signed(g); end end casez (d[7:5]) 3'b?10: begin t3_0 =  1'b1 >>>  t3_0[11] &&  h; t3_0 = ~| {3{g}}; end default ; endcase end 4: begin t3_0[21:11] >>>= g ? f  :  h; casez (c) 4'b0110: begin t3_0 &= {t3_0, e, k}; end default ; endcase end 2: begin begin t3_0[29:16] =  ~^ $signed(f ? s3[2:0]
:  s3); t3_0 =  c |  e ^~  a; t3_0 =  s3; end begin if (! byte'(r2)) begin t3_0 -= $unsigned(d && 
10); t3_0 =  r1[6:2] != 
e[d[7:5]] & 
t3_0[d[2:0] +: 4] <  2'sh0 ^  (t3_0[29:22] ? {b, h[g[4:0]]} :  a); end end end default: begin t3_0 =  b >>  2; begin if ({12'(t3_0)}? h :  r2 // y + z
  ^  /* x */ (b ||  a)) begin t3_0[24:4] =  b !=  b; end else begin t3_0 =
 d === 
      ~& f >>>  8; t3_0 += (d[7] ^~  r1[8] ||  f) |  t3_0 >>  0 ^~  8'd114; end end end endcase end 3'd3, 0: begin t3_0 =  (g |  // y + z
  t3_0) >>  a !=  ~ h[d[4:0]] <  ~ /* x */ b; end 0: begin t3_0 =
       t3_0; t3_0[d[1:0] +: 4] =  c[3:1]; end 2'd1: begin t3_0[28:13] =  (f ===  f[s3 +: 1] ? t3_0 >=  8'b11001 :  7)
|  (1'd1 &&  b); t3_0[22:5] =  c[3:3] >>  2; end default ; endcase q3 <= g
      ===  (9'b10111001 &  unsigned'(a)) ; end
  reg [32:0] w4; always_comb begin w4 = d <<  k >>>  (3 >>  4); casez (c) default: begin begin w4 <<= (a ||  PI) +  // y + z
  'h95  ~^  & (e[c[2:0]]  ? 17 :  a); end begin w4 -= (4'(b)	? {6'(r1), s3}:  16'sh88fe) +  c; case (c) 4'd1: begin w4[31:25] =  + (h !=  a); end 0: begin w4 =  '0
<<<  20'($unsigned(k)); w4 <<= (d & 	r1 // y + z
  >=  b) %  4; end 4'd9: begin w4[15] =  ~ r1 ^  g[6] ^  c[3:2]; end endcase end end 4'b0111: begin w4 <<<= - // y + z
  (g ^ 
d[3] |  (d &&  s3)); end 4'b11?1: begin begin if (d[s3] >>>  f << 
      3 ? e:  16'sh47d) begin w4 =  t5'(4 >=  d[6]); end else begin w4[d[1:0] +: 4] =  + h; end end end 5'd17, 1: begin casex ({a, b}) 2'd0: begin begin w4 =  c ~^  f %  3; end w4[26:11] =  c
      <<  (h[31:16] == 	h) >=  r1[s3 +: 1]; end endcase casex (s3) default: begin w4 =  (5'b11111 ||  d[7]) <  &h; w4[9] =  33'd5175117986 <<<  ^ w4; end 3'b?0?: begin w4[30] &= PU ^~  a; w4 >>= (h  ^~  h[28:23]) -  (b <  /* x */ (b // y + z
  | 
e)); end 3'b?00: begin w4 =  b ? f :  h; end 3'b0x?: begin begin if (c) begin w4 &= 13
      <<  ((w4 ? e :  f) >=  h[15:5]); end else begin w4 =  r1 >>  // y + z
  6 ^  k; end end end endcase end 4'b?111: begin begin if (~^ r1 >=  r1) begin w4 =  f0('0 <<  /* x */ 5, r1); case ({a, b}) default: begin w4 -= 17 <=  a ~^  1 ? a :  r2[0:0]; w4 =  s3; end 2'd1: begin w4 =	 f |  e; w4 = /* x */  |(b % 
      3) %  7; end 3'd6, 1: begin w4[29:29] =  {r2[1:1], s3}; end 3'd7, 0: begin w4 >>= c ^  18; w4 =  a >  2'd0; end 0: begin w4 -= {4{11'((3'd1 ~^  // y + z
  b) // y + z
  > (16'sh4ae3 <  e))}}; end endcase end else begin w4 -= r1; begin if (f[d[2:0] +: 3]) begin w4 =  $signed(a) !=  c; w4[31:31] =  k[38:6] ? 2 :  b; end else begin w4 =  (s3 ? 8'shb5 :  h) %  5'd9; end end end end end endcase w4[11] =  c; end
  always @(posedge clk) q4 <= w4;
endmodule
