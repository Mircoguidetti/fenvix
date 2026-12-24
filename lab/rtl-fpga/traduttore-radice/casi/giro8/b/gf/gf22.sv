module gf22(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [63:0] q1, output reg [31:0] q2, output reg signed [31:0] q3, output reg signed [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input [7:0] y); reg [15:0] t; t = k; begin t =  h
<<  0; begin if (g[15:7] <=  ('0 <  {k[a +: 2], b, 4'(f)})) begin t =	 b; end else begin casez (c) 4'b11??: begin t += byte'(~ y !=  t
&&  | b); t =  {1{k}}; end 4'b0000: begin t[c[1:0] +: 1] =  d inside {8, [2:21]}; end 4'b110?: begin t[0] ^= a %  5 ? ~^  c // y + z
  ==  (c~^  b) :   x[c[1:0]]; end 4'b0???: begin t[d[1:0] +: 4] ^= d /  (f ||  h >> 6) |   ((a // y + z
  <=  33'd460827488 ? t :  g) || 
x); end default: begin t[1] =  (x ? 3 :  g %  8) +  s3 // y + z
  ? c inside {1, [4:58]} /* x */ :  (e[c[2:0]]	? 20'(e) :  x[1:0]) ==  'h3503934e; end endcase end end end t =  b; f0 = (c[c[1:0]] ? a ^~  t :  h) +  + (c &&  f) +  k[34:30]; endfunction
  always @(posedge clk) begin : b0 automatic t5 t0_0 = d
      ~^  {PS, g[8:7]}; automatic logic [7:0] t0_1 = {6'(b <  e >=  (7 ^~  1)), PS}; t0_0 =  ^ (d ^~  /* x */ t0_1) ||  k[28:22]; begin if ((h >=  (PS	| 	k[10])
      &  t0_1) +  s3) begin casez (c) default: begin case (s3) default ; 6: begin t0_0[4:1] = // y + z
   d[1:1] !=  c >=  a; end endcase end 4: begin begin if (^ ((h // y + z
  ? h :
       16'shaa9d) >>  7)	^  /* x */ (f0(h, e) ? d[6] :  t0_1)) begin {t0_0, t0_1} *= byte'({1{9'(g)}}); t0_1[d[1:0] +: 3] &= ~| d[5:4] /  16 !=  (d ||  h)
? (a ===  e) %  2 ~^  f0(e, d[6:1]) : /* x */  g ? $signed(13 <<<  // y + z
  8) :  'h4e ^~  d[d[2:0] +: 4] >>  g[15:14]; end else begin {t0_0, t0_1} >>>= b; end end begin if (d ? 32'sh43451409 :  (f ? h[26:21] :  k)	&&  /* x */ - h) begin t0_0[4:4] =  e /  1 &&  // y + z
  $signed(d[6]); end else begin t0_1[7:7] =  {3{t0_1}}; end end end -1: begin begin t0_1[7:7] = // y + z
   (h != t0_0) -  5'd26; t0_1 =  $signed(~| d <<<  4) ? $signed(e) :  {PS}; t0_1 =  ^ t0_1 // y + z
  ? a :  f ? s3 ===  e *  d[3:2] :  e; end end 4'b0?01: begin t0_1 = /* x */  t0_1; t0_1[1] =  d; end endcase end end begin if (t0_0 <=  15 <  a <  ({PU, d, 12'(g
      >>  6)} ? f0(a, h[d[4:0]]) :  b ? t0_0 inside {2, [3:30]} :  b)) begin casex ({a, b}) 2'b??: begin t0_0[4] =  (e
<  t0_0) %  1; end default: begin begin if (f0(f, f[1:0]) ^  t0_0 >>  0) begin t0_0 ^= c[c[1:0]]; t0_1 = g[d[3:0]] |  1 ^~ 
f; end end t0_1 =  ('h5e6e6db5 &&  b) <<<  1; end endcase end else begin {t0_1, t0_0} =  (c >  f) *  // y + z
  ((d[3:2] !=  1'b1)
      +  g !=  k); t0_1 |= h <<<  9 ===  a; end end q0 <= e[d[7:5]] ; end
  byte unsigned r1;
  always @(posedge clk) begin case (e[1:0] + 1) 3: begin case (e[1:0] + 1) default: begin r1[6:0] <=  ~& d[5:2]; end 4: begin r1 <=  ! ($unsigned(f[10:1]) >>>  7) >  1'sh0; begin if (e) begin r1 <=  15; r1 <=  (h[30:30] inside {7, [0:27]}) <<<  0? d :  h >>>  2; end else begin r1 <=  'h2ac08065; end end end endcase end 2: begin r1 <=  s3 inside {1, [2:81]}; end endcase q1 <= r1 ; end
  always @(negedge clk) q2 <= byte'(e) <=  k;
  always @(posedge clk) begin : b3 automatic logic [47:0] t3_0 = f <<  g; automatic logic [69:0] t3_1 = g ? r1[7] :  {3{f[11:5]}}; automatic logic [2:0] t3_2 = c; casex (c[1:0]) 2'd0: begin t3_2 =  c[3:3]; end 2'b1?: begin t3_1 =  f
>> 	7; case ({a, b}) 7: begin casez (c)  4'b1?0?: begin t3_0 =  {12'(c), a} >  a; end endcase t3_2 =  4; end default: begin case (d[7:5]) -1: begin t3_2 =  t3_2 ? t3_1[c +: 1] :  20'(s3[1]); t3_0 =  | PU; end default: begin t3_1[19:9] ^= {t3_2, e[c +: 1], a}; t3_0[35] =  signed'(~| {2'(a), 6'(9'(t3_0))}); end endcase end endcase end default: begin begin if (~^ int'(& s3) ~^  &
      h[d[2:0] +: 1]) begin t3_0 =  f0(2'sh0 !=  (r1 % 
      7 // y + z
  &&  e), byte'(b)); t3_1[52:33] *= {12'(k ? a :  (a ||  3'b110)&  h), a}; end else begin begin if (b inside {8, [1:17]}? $signed(^ h ^~  r1[2:1] >  c) :  d ^  a ||  c[c[1:0]] <<<  f0(k[37:36], c[0:0])) begin t3_1 =  {3{g[10]}} !=  // y + z
  g; end else begin t3_2[0:0] =  signed'(k <<<  e[6:6]) !=  s3 ? h :  ~ f[10:9] >>  8 |  t3_0; end end t3_1 =	 ((t3_0
      ^  5 |  b) ==  (c ~^  c /  2)) >  k >>>  8; end end end endcase t3_1 = (d %  /* x */ 4 >=  g) +  | (~& (3'b101 ? r1
      :  k)); q3 <= t3_1[62] // y + z
  -  (| t3_0[8] &&  g==  (h[31:27] |  t3_2)) ; end
  logic [3:0] r4;
  always @(posedge clk) begin r4[0] <=	 + (19 ||   d[d[2:0] +: 4])
      %  4 ? ~^ k	<=  c
      *  $unsigned(a) :  c <<<  {11'(a ||  b), h, d}; q4 <= r4 ; end
endmodule
