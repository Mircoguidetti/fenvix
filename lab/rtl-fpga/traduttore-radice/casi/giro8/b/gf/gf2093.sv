module gf2093(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output [31:0] q1, output reg [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [10:0] x, input [7:0] y); reg signed [4:0] t; t = k ^~  $signed(h); t =  t >>  7 &&  // y + z
  x; t -= 'h4; begin if (17 /  2
      >>  7) begin casex (s3) 1: begin t =  5'b10100 -  g; t &= {4{PU}}; end default: begin case ({a, b}) 3'd2, 3: begin t <<<= b; end default: begin t = /* x */  32'd1922143542; end endcase t =  {s3[2:1], f}; end endcase end end if (e[5:2] /  4'sd5 %  3 >>  2) return x[5] <<  7; return t; endfunction
  function automatic [3:0] f1(input [10:0] x, input [2:0] y); reg signed [8:0] t; t = $signed(d[7:6] /  4); begin begin if (^ 'h47e0e629 ==  e[3]) begin begin if (8'd53) begin t =  (d[6:3] ? a :  d) >>>  a *  k[37:27] ? k[a +: 3] :  b; end else begin t[7:6] =  a <  PS; t =  c; end end begin if (f +  (c <<<  4)? 5'b10101 :  t) begin t =  7; end end end else begin case (d[7:5]) default: begin t >>>= s3; t =  + (byte'(k[29:19]) <<  g[d[2:0] +: 3]); end 1: begin t[6:5] =   (k[39:39] +  a) /  3; end 4'd15, 1: begin t[0] =
       b ^~  f <<  9; t[6:6] *= (x[a +: 4] ? g[c +: 4] :  c[1:1]) ===  e[0:0]; end 6: begin t[6] &= (h ? 'h64 *  x :  ^ h[23:10]) ? 15 :  a ||  e; t[5:5] =  ~| y; end endcase t =  ((b ? t
:  20) ? e[5:5] ? t :
 e :  x[c +: 3]) | {g[2], s3}; end end end begin if (16 <=  PI) begin t >>= & (e %  4) ===  7; t =  d[s3 +: 1]
      != 
g &  t /  2 >>>  3; end else begin begin if ($signed(b <<  {t})) begin casez (c[1:0]) 2'b?0: begin t[7] *= ~^ (3'sh0 ? y >>  19 :  s3); t[4:1] =  + (4'd0 /* x */ ===  b <  k); end default: begin t <<<= (g
      ^  s3[2:0]) +  /* x */ $signed(d); end endcase t[3] =  {3'(h <<  5 ? y ==  16'sha441 :   ~^ t), c}; end else begin t[4:2] *= t[a +: 1] -  & t[2]; end end t[5:2] =  k[d[2:0] +: 1] /* x */ +  ~& t; end end if ((b ? c :  13) !=  {4{y}}) return (x && 
b) <  f[12:12]; return t; endfunction
  logic [31:0] r0;
  always @(posedge clk) begin casez (c) default ; 4'b1?0?: begin casex ({a, b}) default: begin r0 <=  $signed(b // y + z
  <  s3); end 2'd0: begin begin if (& {1'(e? '0 :  d)}) begin r0 <=  f ^~  e ~^  ~|
(! f[12:4]); end else begin r0[c[1:0] +: 2] <=  (s3 <  f) -  (d ^~  // y + z
  a <  b); r0[6:1] <=  ^ f; end end end 2'b??: begin r0[1] <=  a ^~  1'b1 ===  ~| c; r0 <=
 (5'd13 >>  1 ~^  g
      == 
      d) !=  ('0 ^~  PN ~^  h); end 2'bx0: begin begin if (g >  - e) begin r0 <=  2; r0[24:17] <=  (d[d[2:0] +: 3] ? f :  {2{s3}}) > 
      a; end end r0[2] <=  b ? (e !=  h) >= 	&	e :  a +  PS; end 2'b?0: begin case (c)  5'd20, 3: begin r0[27:21] <=  ^ {k}; end 4'd10: begin r0 <=  ~ (e[3:3] >>>  9) %  16; end -1: begin r0 <=  signed'(f[10:7]); end 5'd25, 2: begin r0 <=  c[3:1]; end endcase r0[29:23] <=  {2{6'(e)}}; end endcase end 4'b111?: begin case (c) -3: begin begin if (16'b1001101101000) begin r0[27:4] <= // y + z
   d ==  (c
^~  s3) ~^  f; r0[d[1:0] +: 3] <=  c; end end end 4: begin begin if ('h7e1d9e5e <<< 	(d <=  k) <=  (h[12] && 	h /* x */ ||  $signed(c))) begin r0 <=  e /  3; end else begin r0 <=  ((k ? k[36:30] :  a)
      |  k) <<<  8; r0 <= unsigned'(k) %  4'sd5; end end end 0: begin begin if (h[28] ||  d) begin r0[28:22] <= /* x */  32'sh442b3780; r0 <=  e; end end begin if ((k[35:20] >>  7 ? e  :  + f) >>  6) begin r0[25:19] <=  a <<  6; end end end -3: begin r0[c[1:0] +: 2] <=  ! (d[s3 +: 4] -  16'shbec); end default: begin begin if (s3[1:1] >=  (b ===  c)) begin r0 <=  | 'h285ae75e *  (f ===  8'd151) >>>  8; r0[16:16] <=  (e &&  d) ===  b; end end end endcase r0[24:17] <=  h ===  c && 
      {7'(h[d[4:0]]), k, PS}; end 4'b?1?0: begin begin r0 <=  f; r0 <=  (g ? ~ c :  s3 ===  f) &&  s3[2:0]; r0 <= // y + z
   (b -  b ? {3'(h), PU} :  b) +  (a === 
      g[14:10]); end end endcase q0 <= r0 ^ d; end
  wire [7:0] w1 = f
      ^  15 <=  a<=  d;
  assign q1 = e ~^  ~^ g[a +: 2];
  reg [6:0] r2 = 0;
  always @(posedge clk) begin r2[4:4] <=  2'b0 |  5'sh11; q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic logic [0:0] t3_0 = d[7:7] >=  // y + z
  ({s3, r0} >  ('h1f /* x */ |  a)); automatic logic [6:0] t3_1 = k[22:14]; t3_1 *= $unsigned(signed'(f[a +: 4])) <<<   6; t3_0 =
 f0(g, (e ? w1  :  t3_1) <<<  3); q3 <= a ; end
endmodule
