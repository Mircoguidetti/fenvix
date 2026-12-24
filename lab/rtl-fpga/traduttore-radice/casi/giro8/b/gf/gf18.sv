module gf18_c4 #(parameter N = 3, parameter signed [5:0] K = 10) (input clk, input signed [32:0] x, input [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf18(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [12:0] q1, output reg signed [0:0] q2, output reg [7:0] q3, output [23:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [3:0] w0; always @* begin w0 = ! b* 
($unsigned(s3 +  b)	^~  k); begin if (b) begin case (e[1:0] + 1)  4: begin case (e[1:0] + 1) 4: begin w0 *= b <<<  6 <  h; w0[1:1] =  {e, h, b}; end 4: begin w0[2] =  (k ? w0[3:3] %  8 :  h) *  (f ===  k[22:2]) + 
c; end default: begin w0 =  w0[c[1:0]] inside {2, [3:33]}; w0 >>= PS ==  ~& /* x */ f != 
      (g &  5'sh1f)
? ^({1{f}} ==  f) // y + z
  :  b; end endcase begin w0 =  h ||  f; w0 <<<= (b  &&  (h  ? w0 // y + z
  :  'h59420920)) * (w0 *  d[d[2:0] +: 2] << 
      4); end end 4: begin w0 += e; w0 =  a <=  (PN ===   b <<<  4 ? a :  {2{c}}); end endcase end end w0[1] =  (g &  f inside {6, [0:9]} ? k ? {4'(a), b, e} :  e /* x */ :  d)
<  ((PU
? 2'b1 :  c) ===  // y + z
  (6 ? PN :  k[c +: 3])); end
  always @(posedge clk) q0 <= w0;
  shortint r1 = 0;
  always @(posedge clk) begin r1[2] <=  c[0:0]; q1 <= r1 + 1; end
  logic [32:0] w2; always_comb begin w2 = 1'b1; case (s3) default: begin casez (e[1:0] + 1) default: begin w2 -= $signed(h
      ===  c) >>  // y + z
  3; w2 =  c <=  // y + z
  c[3:3] ==  d[6:6]; end 1: begin w2 ^= ({a} ? b ? k :  w2: // y + z
   b
>>>  3)
      ===  a <<  2; w2[32] =   (r1[7:4] inside {0, [3:53]})
      >  ((3 ||  k) <=  & s3[2:0]) >=  (s3 ? & s3 :   c); end 1: begin begin if ((~^ (w2 ~^  c) ===  ~^ g) <<<  (+ w2[c +: 4] >  w0 >>  2)) begin w2 =  $unsigned(w0 /  + e[s3]); end else begin w2 =  d inside {6, [4:66]} ||  ~| w0[3:3]; w2 =  ~ (a  ^  k[38:34]); end end end 2: begin w2[12:10] =  9'(d[2] ===  f &&  w2 +  s3) ===  {d, r1, e}; end 4: begin case (d[7:5]) 4'd8, 0: begin w2[28:26] =  (4'b1101 >  h) %  4 >>  7; w2 =  $signed($unsigned(b -  h))	&  t5'(h[21:18]) >>  5 !=  ~^(d %  16); end -3: begin w2 += ! $signed(8'd55); end default: begin w2 =  (g +  g ? b <  b :  b) ==  11 ? 2'd1 /* x */ :  (d <<  4) /  7; end endcase casez (d[7:5]) -3: begin w2 =  {w2, PS, s3} /  (s3 !=  $unsigned(g)) ? & (s3 inside {1, [2:33]}) /* x */ :  ~ (r1 ^~  17) !=  c; end endcase end endcase w2 =  $unsigned(c[c[1:0]]	? f[10] %  c :  {a, PS, s3}) ? $unsigned(a /* x */ <<<  5)	-  ! (d
>>  s3) :
       r1; end 6: begin w2[20] =  r1[11]	*  (4'(b) +  14); end 3'd0: begin begin if (b inside {4, [2:40]}) begin begin if (((e |  g ? r1[12] >=  b : s3) ? e ^~  a :  s3[2:2]) &&  1) begin w2 &= (g[c] /* x */ ? {4{e[6]}} :  d)&&  PS; w2 >>= c inside {6, [3:66]}; end else begin w2 =  h <<  a <<  1
      &&  ((w2[32:7] ? f[d[2:0] +: 3] :  w2[15] ? s3[2]	:  a)	|| 
b); end end end else begin w2[13:7] =  w0 inside {0, [1:84]}; begin w2[18:15] =  | 'h6f
      ^~  5'sh0 !=  g >  '1; end end end casex (c[1:0]) -3: begin w2[c[1:0] +: 1] =  -
      g <<<  8; end 1: begin case ({a, b}) -3: begin w2 >>>= + f[7:5]; end 3'd3, 2: begin w2 =  d ? '1 ? {k, w0} :  h /* x */ :  (~^ c // y + z
  ? $signed(r1[13]) :  e // y + z
  <  g) %  3; w2 =  (16'sh3166 ^~ 
      s3) <<  ^((19 <=  h) +  (e<<   9)); end default ; endcase end 2'd3: begin begin if (s3[0:0] ===  s3) begin w2 *= signed'(e ==  s3) &  h; w2 =  ~| r1 <  (s3[1:1] |  (b ||  a)) !=  (- (d >=  h) ? a :  e); end end end default: begin w2 &= {5'(a)}; w2[26:25] = (c[1:0] /  1 ~^ 
$unsigned(w0)) !=  {k}
&& b <  (c >   g[9]) ===  ($signed(e) ^  g); end endcase end endcase end
  always @(posedge clk) q2 <= w2;
  bit signed [9:0] r3;
  always @(posedge clk) begin begin begin r3 <=  | w0[c[1:0]] <<  8 >  (d /* x */ ^~ ^ 17); begin r3 <=  $unsigned(e inside {7, [4:67]}) |  {s3[1:0], d}; end end r3[7:6] <=  (~& (g[2] &  d)!=  d)  >>  9; r3 <=  {2{a}}; end q3 <= r3 ; end
  gf18_c4 u4 (clk, r1[13:5] &&  /* x */ s3[2:2] <  5'sh1 ? k[c +: 3]
      ===  s3 :   ~| 4'd8, h, q4[15:0], q4[23:16]);
endmodule
