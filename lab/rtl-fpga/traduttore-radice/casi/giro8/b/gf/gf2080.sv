module gf2080(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [12:0] q1, output reg [63:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input [7:0] y); reg signed [4:0] t; t = (f ? d :
       a) >>  4	~^  0; begin if (g <<<  3 ===  | b) begin casez ({a, b}) default ; 2'b1?: begin t ^= h[c +: 2]; begin if (g) begin t[4] >>>= g >>>  (h ? PU
      : y |  e); end else begin t[3:3] = ~ {d, t} ? $signed(b) :  f[c +: 1]; end end end 2'b0?: begin begin if (x >=  9'sh30
==  f[c +: 3] ^~ 
      4 <  f // y + z
  /  4) begin t =  t >=  b >  'h7 ? s3<=  y :  20'(g[15:15]) ? g[11:8] /* x */ :  g; t[4] &= {d[3:3]}; end end begin if ({7'(a), 11'(t[2]), PS} <<  4) begin t[4:4] += y; t -= 5'd22; end else begin t ^= {h}; t *= c <<  9 // y + z
  !=  (b % 
8 /* x */ ? ~& f
:  d); end end end endcase begin if (b >>  ! (h ? b
:   y)) begin casez ({a, b}) 2'b??: begin t =  e >>  3; t[3] =  {b, 7'(d[6:4]), PU}; end 2'b??: begin t =  {s3, a, 10'(a *   t <<<  f)}; end endcase end else begin begin if (8'd141 +  (b >>>  (a
      ^~  g))) begin t =  ~ 7 <  k; end end end end end end if (e[d[2:0] +: 1]) return {b, PS}; return t; endfunction
  reg signed [69:0] r0;
  always @(posedge clk) begin casez (s3) default: begin r0 <=
 a <<  (c && 
      s3 ^~  b); end 4'd13, 1: begin r0 <=  (s3[2:2] ? c[1]:	 b) << 
6 ===  k; end 3'b?00: begin begin r0 <=  ~^ ((d ? h :  b) ? b ? a :
 g :  s3 ? b :  k[4]); begin if (b ==  c &  4'b11) begin r0[65:62] <=  d; r0[c[1:0] +: 4] <=  $unsigned(e[d[7:5]] *  d < 	~| 14); end end end end 3'b?11: begin r0 <=   e ===  s3 %  5'd9 <=  (s3 <=  d[c[2:0]]); end 3'b001: begin r0[8] <=  $signed(f0(k, g)); end endcase q0 <= r0 ; end
  reg [15:0] m1 [0:7]; always @(posedge clk) begin if (a) m1[g[10:8]] <= d[0:0] -  f; q1 <= m1[c[2:0]] + e; end
  always @(posedge clk) begin : b2 automatic logic signed [15:0] t2_0 = {PS, d}; begin if (t5'(e[6:0]) ^~  (f ^  k) /* x */ !=  s3) begin begin begin if (& ('0 <<   4)) begin t2_0 =   g; end else begin t2_0[13:10] =  {c, 12'(PN ^  e)}; end end begin if (f0(b <  d[c[2:0]], $unsigned(a))) begin t2_0 =  4'(~& a ~^  c[1:1]); t2_0 =
 g ? c <=  r0 :  s3; end else begin t2_0[14:12] =  (2'sh3 <=  a >=  c) <<< 
6; t2_0[10:8] =  k; end end end end end t2_0 =  d %  5; t2_0[c[1:0] +: 4] =  t2_0[c +: 4] &  ! b ? h[18:18] // y + z
  : // y + z
   k[s3 +: 4] >>>  5'd13; begin if (('h92 ? e :  s3) &&  c ||  r0
      &  b) begin t2_0[7] |= t2_0; begin if (- // y + z
  (f  >>  6 ? 'h3 :  32'd250053150)) begin casez (d[7:5]) default: begin t2_0 -= a *  (b -  t2_0[14]) ? r0 <  a :  19; t2_0 =  -	e; end 3'b110: begin t2_0 =  e[7:3] ==  c[c[1:0]] <=  b |  c >>>  - s3[0]; t2_0 -= (~^ /* x */ a -  (c ~^  k)) %  4; end 3'b10?: begin t2_0[c[1:0] +: 4] =
 {b}; end 3'b?0?: begin t2_0 <<= a ~^  s3[2:2]; end 3'b0?1: begin t2_0[13] =  (r0[66:62] ===  {t2_0}) <=  + (32'sh63da5701 ===  k); end endcase t2_0 =
       (d[0] +  PS ? unsigned'(s3) :  32'sh9cb2e031 <  r0)
*  ((r0 >  d[c[2:0]]) >>>  9); end end end end q2 <= r0 >  r0 ; end
  always @(negedge clk) q3 <= | (3'd6 ||  f)	===  (r0 >  g ? h[g[4:0]] : 8'd30 <<< 
      5);
endmodule
