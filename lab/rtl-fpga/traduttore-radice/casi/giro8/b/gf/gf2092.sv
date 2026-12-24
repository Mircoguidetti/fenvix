module gf2092(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [3:0] q0, output reg signed [32:0] q1, output reg [3:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [7:0] x, input signed [7:0] y); reg signed [15:0] t; t = ~ 'h5aa1df05; t[c[1:0] +: 2] =  e /  3 ==  (x[5:3] ? a :  2'd0) ||  32'sh9af8da12; if (e !=  e >>  f[3:3] -  f) return 4'd5; return t; endfunction
  wire [35:0] w0 = s3 ~^  b;
  assign q0 = ^ a;
  logic [2:0] w1; always @(*) begin w1 = (b <  b) *  c; case ({a, b}) 3'd3, 0: begin w1[0:0] =   $unsigned(c +  PS) <<< 	4; begin begin if (e &  e[d[7:5]]) begin w1 =
       e ? c[0:0] :  'h5f; end end case ({a, b}) 2'd0: begin w1 ^= d[2] /  3'sd2; end 2'd1: begin w1 =  (8'shb4
^~  33'sh1965752bb >>  5) <= e; w1 =  d <<  (e > 	s3); end default: begin w1 =  $signed(1); end endcase w1 =  (& 5'sh7 -  w1)
      / 
3; end end 3'd6, 2: begin casex (d[7:5]) 4'd3, 1: begin w1 =  h ^~  f[11:9]; w1 =  s3 <  4'd4; end 3'b?01: begin begin w1 =  1'd0 ^~  (f ||   c); end w1 |= w0; end 3'b001: begin w1 =  (w0 >= 
^ b) <<< 
5; begin if (w0 // y + z
  *  ^ w1) begin w1 =  (2'sh2 &  w1) ==  d <=  b	===  d; w1 =  2'd2 /* x */ ^  ('h7ed31cf &&  k) >>> e[a +: 4]; end else begin w1 =  ! $unsigned(1'd1); w1[1:1] =  (b ^  w0) -  (s3 +  (w0[26:4] |  h)); end end end default ; endcase begin if (b &  w1	*  s3[2:2] /  7) begin w1 =  ((1 ? a :  s3) &  // y + z
  e[7:7]) <=  d >>  h[29:24]; w1 =  (f[12:12] &  (16'b1101000000011011 ? 33'd2347098052 :  k[c +: 1])) <<  d; end else begin begin if (w1[0]) begin w1 =  $unsigned(a /* x */ ||  4) ? + b :  d % 
      4
? ~^ w0[d[2:0] +: 1] :  s3; w1 <<<= ~  (f0(c, d[5:3])
-  a); end end w1 =  ^ h[31:22] |  (k[20:19] ||  g[7:4]); end end end 2'd1: begin w1[2:2] =  d[5:2] >  s3; case ({a, b}) 2'd2: begin case ({a, b}) default ; -1: begin w1 >>= s3 >  (e ==  9'b11100); end 3'd7, 2: begin w1 =  b !=  a >>>  9; end 3'd2, 1: begin w1 += k >>>  5 ? s3 :  a *  (g ^  h); end endcase end default: begin w1 <<<= 20'(f[8:8]) >>  9; w1 -= s3 ||  g ? c[2:1] :  & 16'd48279; end endcase end -1: begin case (s3) -3: begin w1[2:2] >>= a >=  9'd304; w1 =   (c != 
      w0) <  (5'b10111 >=  w1)	? b  * 
      (9 ? h :  11) : // y + z
   w1 <<<  0; end -1: begin w1 *= + {3{g}}; end 5: begin begin if (h) begin w1 =  f[d[2:0] +: 2]; end end w1 >>>= f[10] ? s3[2:2] :
 c[1]; end default ; endcase end default: begin case (c[1:0]) default: begin begin w1 *= h <<  1; w1 =  (('0 &&  k[22:19]) |  w0) ^  c; w1 =
       a >=  ~^ b; end begin w1 =  e >>  7 &  k !=  s3[0] &&  // y + z
  f ~^  e; w1 += $signed(17); w1 =  w1	+  h !=  $unsigned(a) ^ 	w1; end end -2: begin w1 =  f0(k >  8'd61 ? e == 
h	: /* x */  PI, e // y + z
  >  c |  | e); w1 -= a; end -2: begin begin if (b <<<  6) begin w1 =  (a +  8'sh2f) %  2; w1 =  {1{11'($unsigned(a))}}; end end w1[1] =  w1 < 	a <<  1; end endcase end endcase w1 -= w0; end
  always @(posedge clk) q1 <= w1;
  reg signed [7:0] m2 [0:7]; always @(posedge clk) begin if (d) m2[d[2:0]] <= ~| $signed(f); q2 <= m2[c[2:0]] * d; end
  always @(negedge clk) q3 <= - w0;
endmodule
