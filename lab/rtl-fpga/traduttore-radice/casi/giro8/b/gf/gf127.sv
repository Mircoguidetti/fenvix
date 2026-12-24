module gf127(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [31:0] q1, output reg [63:0] q2, output reg signed [63:0] q3, output [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = PN; begin if (unsigned'({f, 1'(k), s3} >  h)) begin t <<= (2'sh2 ? 'h4eddc3da ===  a // y + z
  :  e) ? b :  y; end else begin begin if (t >>  // y + z
  2) begin t[3:3] =  (g ||  0) <<  8; end end end end if (a == 	{10'('h4a), PS, k}) return $signed(b); return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [6:0] t0_0 = ~ c[1] &&  a >>>  5; automatic logic signed [31:0] t0_1 = 3'd4 <<  9; t0_1 =  k
<=  c; begin casex (e[1:0] + 1) 2: begin t0_0 <<= e[5:5]; t0_0 *= d[2:2] ? c / 
      8 -  ~| d[3:3] :  (t0_1[25:11] ||  t0_1) >>  4; end default: begin casex (e[1:0] + 1) 0: begin t0_1[18:10] =  ^ t0_1
===  (s3 ||  h); t0_0 =  'h7 >=  f0(a, t0_1) ==  b; end default: begin t0_1 =  s3 >>  1; t0_1 =  $signed($signed(a) |  h); end endcase end endcase begin if ((a <  k[34] -  '1) >>>  7) begin t0_1[5:0] =  t0_1 <<<  t0_0; begin if ({9'(t0_1[c +: 2]), PS, PU}
<<<  6) begin t0_0 =  f[2:0]; end else begin t0_0 =  h; end end end else begin t0_0 =  (t0_1 <=  k[23:16] |  k===  s3) +  (16'd48642 !=  e[7:7]); end end end t0_1[19:3] ^= (g || 
h
      |  k) |  (g ^  e) -  (f[10:0] >  c); case (s3) 4'd0, 0: begin begin if ($signed((t0_1 |  g) ==  (a ? d :  d))) begin begin if ((b ~^  s3)  &  ~^ $signed(g)) begin t0_0[5:5] &= f[10:10]; end end t0_1[3] =  '0 >=  /* x */ (t0_1[c +: 4]
      <  t0_0) >>>  0; end end begin begin if (11 <  (3 ^~  k) ||  $signed(a) >>  9) begin t0_1 *= $unsigned(~ f); t0_0 =  $unsigned(h); end else begin t0_1 &= b
*  (t0_1 !=  s3	^~  // y + z
  (s3 |  // y + z
  5)); end end t0_0 =  17 /  5; end end 4'd7, 0: begin begin if (f ? h %  3 * 	a /* x */ :  a >>>  4) begin case (c[1:0]) -3: begin t0_0[6:1] =  s3 &  b; t0_0 += 5'b1100>>> 
      6; end 3'd1, 3: begin t0_0[0] =  int'(f <  e)  <=  + (f !=  g); end 2'd0: begin t0_1 ^= ~| 4'(k ? t0_1[2]:  k[39:18]); t0_0 ^= s3; end endcase t0_1 = /* x */  ({t0_0} ^  t0_0[3:1]) * 
$unsigned(t0_1); end end begin if (PS) begin t0_0 =  t0_1[26:23]; end else begin t0_0 ^= ((t0_1 ==  t0_1) <<  4) -  c; t0_1 <<= (t0_1 >> 
t0_0 ^  d) &  (f[7] ? c
:  b); end end end 4'd4, 1: begin t0_1 =  s3; end -1: begin begin t0_0[2] -= 9'((e[3:3] |  s3) >>  a); begin if (33'd7239510764  ==  a) begin t0_0 =
 b /  4 +  $signed(e); t0_0 =  h[31] // y + z
  %  5'd9 %  3 |  t0_1[29:26]; end end t0_1 =  t5'(10) !=  h; end end default ; endcase q0 <= t0_1 ||  s3 ==  c ; end
  reg [47:0] r1;
  always @(posedge clk) begin begin if ({k[a +: 4], PU}) begin case (c) -2: begin r1 <=  h[19:18] &   e[a +: 2] ? {f[c +: 1], g, PU} :  c[c[1:0]]; r1[d[1:0] +: 3] <=  k[d[2:0] +: 4] *  s3; end 5'd27, 2: begin begin r1 <=  b ~^  h; r1 <=   b; r1[47:31] <=  {h, a} ^~  ~
      d[s3]; end end 5'd0, 1: begin casex ({a, b}) 2'd1: begin r1 <=  h >  'h5 &&  s3; r1 <=  !  e <=  f
? d :  (1'd0 ~^  b)	>  (a === 
      d); end -2: begin r1 <=  f ^~  $unsigned(f >=  h); end 2'b?x: begin r1 <=  g; end default: begin r1 <=  - a &  f[9:8] ? d :  & s3; end endcase end -1: begin r1 <=  4||  a; end default: begin casez (s3) 3'b011: begin r1[18:15] <=  (e ? f :  13) <<<  5; end 3'b000: begin r1[46] <= // y + z
   b; r1[c[1:0] +: 1] <=  {3{c}}; end 3'b1?1: begin r1[c[1:0] +: 3] <=   {2'(s3 ~^  'h97), f[8:1], 3'(19 ==  f)}	*  a; r1 <=  signed'(e[d[7:5]] !=  s3); end endcase begin if (f >=  ($signed(h[g[4:0]]) !=  f0(32'shf1929510, a))) begin r1 <=  b %   4'sd5; r1 <=  (h	? e :  d)  >  $signed(~  a); end end end endcase r1 <= a; end else begin begin if ($unsigned(signed'(2'd3)) <=  c) begin r1 <=  5 /  1 ||  a ? ~ (f[7:6] ^~  e[7:1]) :  f; case (c[1:0]) -1: begin r1[6] <=  ~^ (e[7:5] ? 2'sh3
|  f:  k[14:8] !=  f); end 2'd1: begin r1[32:26] <=  {k}; r1 <=  - // y + z
  d; end 3'd0, 1: begin r1[1] <= /* x */  d; end 3'd2, 0: begin r1[41:29] <=  byte'(d <<  0); end default: begin r1[c[1:0] +: 2] <=  4'(h[14:3] // y + z
  &  e)
      ? k /* x */ *  a :   k[21] ^~  d ~^  // y + z
  g <  // y + z
  16'she7b7; end endcase end else begin r1 <=  & s3[0] +  ! ('h12c9fbd7 ^  c); begin if (- (f ^  a)) begin r1 <=  b; r1 <= // y + z
   (a ^~  (a ||  e)) <=  {8'(s3 ? h[26:22] :  e), b, 7'(d)}; end end end end r1[28] <=  (s3 >=  (g ^~  /* x */ a)) + s3; end end q1 <= r1 ; end
  logic [2:0] r2 = 1;
  always @(posedge clk) begin r2 <=  k ^~  k ^  g; q2 <= r2 ; end
  reg signed [15:0] m3 [0:7]; always @(posedge clk) begin if (g) m3[s3] <= ~& (33'd3471415478 & 	s3) !=  (+ f ^~  (b ? s3 :  e)); q3 <= m3[h[2:0]] * d; end
  wire [7:0] w4 = (4 ? $signed(g[14:14]) :  g[11:11]) -  (+ f[2] ? e :  33'd4124391717 *  '0);
  assign q4 = (g ^  e) +  g;
endmodule
