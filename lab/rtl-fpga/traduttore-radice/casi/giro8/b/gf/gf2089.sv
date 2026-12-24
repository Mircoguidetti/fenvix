module gf2089(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg [12:0] q1, output signed [3:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = x; t -= ~ t; begin if (s3) begin begin if (y <<<  0) begin begin t =  (y ? '1 &&  b	:  e) ===  (e[5:3] ===  f >>>  '0); t[14:3] |= a <<<  (y <  g ? x :  x &  s3); end end else begin begin if (~^ (^ k[32:21] >>   5)) begin t[11:10] >>>= 9'(c[2:1]) ? (e &  14) +  6:  11; end end t[5:1] =  f; end end begin if ((+ a ? b :  d[5:4] > 3'sh7) ===  (d && 
      a) >>>  9) begin begin t =  g !=   1'b0; end end else begin begin if (h << 3
      &&  (h ||  x)) begin t[9:4] |= (s3 !=  c) >>  s3 <<<  // y + z
  9; t =  32'd3788247039; end end begin t *= $unsigned(c); t =  t[d[2:0] +: 4]  >>>  5 ===  a ? e[7] :  ~& b; end end end end else begin t[14] <<<= g >>  1>  (a ? a // y + z
  :  h) /* x */ ^~  (x ^~  x); end end t =  {1{d}}; f0 = {PU, s3} ~^  y; endfunction
  function automatic [3:0] f1(input signed [7:0] x, input [2:0] y); reg signed [15:0] t; t = s3 >>  0; case ({a, b}) 2'd0: begin casex (e[1:0] + 1) 0: begin begin if (t[c] <=  c &  s3) begin t -= d? 3 ? c :  x ? f :	 b /* x */ :  (k[c +: 2] ? 0 :
 k) >>  0; end else begin t = /* x */  9'((17 <=  x) % 
      7); end end begin if (h > 
      (g ? b :  s3) ||  (e[d[7:5]] ? 1'b0 :   'h3) ^~  (t ~^  x)) begin t[13:13] =  h |  (y|  x[6:1]) <<  (s3 ? s3 :  t); end else begin t[9:8] >>= b /  3'sd2; end end end 1: begin t[9:3] =   (h ===  c[2]) /* x */ <  k[d[2:0] +: 3]; begin if ((e ^  e
>  t[13:13]) &  $signed(f) !=  (x[3:2] ? a :  y)) begin t =  10 |  |t[c]; t <<= (c[3:3]
? t
:  c) >  h /  8; end else begin t =  (d <=  c[3] !=  k) +  ({PS} ===  f); t =  & ((d >  PU) // y + z
  *  /* x */ (4'shb ==  32'd728795612)); end end end endcase t[11:9] =  h[d[4:0]] >>  8; end 0: begin t[2] &= 2'd1; begin if (4'(s3 != 
h)) begin t[2:2] <<<= PN +  + s3; t >>>= (f[10:5] &  x) -  (d >  (e ||  s3)); end else begin begin if (~^ c) begin t[4] >>>= g; t &= x[a +: 3]; end end begin if (y) begin t[c[1:0] +: 2] =  (e[d[7:5]] ? g <  // y + z
  h :  x // y + z
  -  a) >=  + x[3:2]; end else begin t >>= unsigned'(c&&  a); end end end end end 3'd6, 0: begin t -= c; t =  g
      ===  | x; end -2: begin t =  (d ? a :  c &  'h789c0f1b) <  (y &  (k ||  k)); end default: begin t =  k[d[2:0] +: 1]; end endcase f1 = e && ('h5 ? x
      -  s3 :  d -  f); endfunction
  always @(posedge clk) begin : b0 automatic logic [3:0] t0_0 = e ^~  g[14:7]; begin if (h[d[4:0]]) begin case (s3) 3'd2: begin t0_0 -= (a /* x */ >  k[c +: 4] ? 5'b1 <<  9 :  h) >>>  6; end 6: begin t0_0 += f[3:2] /  3'sd2; begin if ($signed(b >=  d[1]) ? 1'd1 :  h <  16'sheb1c &&  h) begin t0_0 =  ! (k -  s3[2:2]); t0_0[0] =  ~& /* x */ (g  ? g :  s3); end else begin t0_0 =  8; end end end default ; endcase end end begin t0_0[3:1] |= 0
&  f; begin if (d >  (h |  b) * 	c[c[1:0]]) begin begin if (f) begin t0_0 =  c; end else begin t0_0 -= (6 +  c ? d :  h[10:3] -  'h6de6c177) // y + z
  ? {d, PS, b} :  (c ==  f) -  (g	&& 	d[c[2:0]]); t0_0 =  '1; end end end end begin if ($unsigned(c[3:2])) begin t0_0 =  b ===  (g ||  k); begin if (~| a) begin t0_0 =  f1(signed'(h), d[4:2] >  e[5:5]); t0_0[3:3] =  k ^~  $signed(e); end end end else begin begin t0_0 -= {1{b}}; end end end end begin t0_0 =  (a ^~  s3 ? $signed(t0_0) :  e) ^  g ==  t0_0[0:0]; t0_0 &= d[6:6] *  d !=  t0_0 ~^  d[7:6]; case (e[1:0] + 1) 1: begin begin if (5'd14 &&  'h8b) begin t0_0 =  {b, PU, a} >>>  8; end else begin t0_0 <<= {a, b, c}	/  4'sd5; end end t0_0[3] =  k[c +: 1]; end 0: begin begin if ('0) begin t0_0[3:0] =
 c[c[1:0]] -  h  <<<  7 >  a >>>  6; t0_0 = // y + z
   a <<  t0_0 /  8 ? (s3 ==  g) -  (PU >>>  7) :  ~& b; end else begin t0_0 =  g <  ! (1 >=  g); t0_0 =  k[21:15] /  1; end end end 1: begin t0_0 =  a <= ~& s3; end 4: begin t0_0 =  g !=  f[2] == 
      s3 ||  t0_0 <  3'b111; t0_0[0] =  $unsigned(g); end default: begin begin if (((b ||  // y + z
  a) & 
      d <<<  3) %  5'd9) begin t0_0[3:3] <<<= 17; t0_0 >>>= e; end else begin t0_0 =  - $signed(2'sh0); end end end endcase end q0 <= b ; end
  always @(posedge clk) begin : b1 automatic logic [15:0] t1_0 = {c[3:3], e, PS}	/ 
8; t1_0[15:13] =  d &  d >>  /* x */ 5; t1_0 =  $unsigned({5'(f), PS, s3}); begin if (12 ? d[s3 +: 1] : ~ (t1_0[13:13] >>>  2'b1)) begin t1_0[d[1:0] +: 3] =  s3|   e[6:5]; end else begin begin if (+ c >=  byte'(k[a +: 4]) >=  '1 *  b) begin t1_0[9] -= ^ h; end end casex (s3)  -3: begin t1_0 =  (c[3:3] ==  e[6:5] >  b) >  ! (e[3] +  k[10]); t1_0[9] =  d[6:1] *  a; end endcase end end t1_0[10:0] =
 e ? ~| e :  e; q1 <= 3'b11 &&  - a ; end
  wire [19:0] w2 = ((c ^  f) >=  b) %  3;
  assign q2 = & (k >=  f);
  always @(negedge clk) q3 <= w2;
endmodule
