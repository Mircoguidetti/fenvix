module gf1193(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [63:0] q1, output reg [12:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [7:0] x, input signed [7:0] y); reg [4:0] t; t = k[39:37] %  8; t[4:4] >>>= d; begin if ((~ b ===  k <<<  2) <<  y) begin begin t *= {12'(PI // y + z
  %  1), e, a}; begin if ({PS, 9'((5'shb ? t :  d[a +: 4]) ===  k)}) begin t =  s3; t =  (3'd0 &  c)
      -  ((k ? y[6:2] :  h) ^  /* x */ x); end else begin t[4:0] >>= {t, 11'(t[4:0] ? b :  y), x} -  (4'b1000  <  a ||  d); t[1] <<= (e[7:4] <  e) <<<  4 ==  f; end end end t =  ~ (c % 
      5'd9 <<<  x[5:5]); end else begin t =  h[16] -  (33'b11000111010101011100111010000010 +  c) ~^  b; t[4:4] <<= a %  // y + z
  16; end end t ^= {1'(k | k), g} ? (t[4:1] ? g :  g[1:0]) /  8  :
       s3; if (g) return {PU}  >>> 
      t +  b ? - /* x */ c ? 32'd2612123253 :  b :  t != 
      a; return t; endfunction
  logic signed [32:0] w0; always @(*) begin w0 = b; case (s3) 0: begin begin if (unsigned'(d) |  f0(w0, a)) begin w0 *= {PU, 2'(s3), 1'((s3 ? c:  e) ? a :  h)}; w0 =
 'h0; end else begin w0 =  a ===  'h674359e0; end end case (d[7:5]) 4: begin case (c)  4'd1: begin w0 ^= ~& (c <<< 
      g); w0 =  f[10:4] %  8; end 2: begin w0[25:24] |= - // y + z
  w0 >  {PU, PU, s3} ==  f; w0 |= (3'sh2 ||  s3 ? d :  k[23:12]) -  f; end 7: begin w0 =
       ('0 ~^  f) <=  0 <  // y + z
  (e ? k[30:20] /  7 :  h); end endcase end 3'd5: begin begin if (~ ('hf7 <= 
f)) begin w0 =  (f /* x */ |  b) <=  e[6:5]; end end case (d[7:5])  -1: begin w0[29] =  e; end 3'd6: begin w0 =  f0(a, g[d[3:0]] ? d[7:7] ? k :  c[3] :  - k); w0[c[1:0] +: 2] =  b *  g[a +: 3]; end 0: begin w0[32:32] =  c[c[1:0]] /* x */ &&  g ? b ? b :  c :  b >>  5; w0[9:7] =  a -  (k
      != 
3); end endcase end default: begin w0 =  w0 !=  a /* x */ >>>  6; end endcase end 3'd0: begin w0 <<<= {3'(f[a +: 4]), d} |  d; end -2: begin w0 =  (k ? e >=  f :   'hf6) +  $signed(k !=  a); begin if (c) begin begin if (~& f0(k, PN)) begin w0 >>= $unsigned(a || 
(f ? d :  e)); w0[21] <<<= g; end else begin w0 =  a ===  b -  k; w0 =  c >>>  2 >> a ===  c[1:0]; end end end else begin begin if ((s3 >  g  ^~  (8'd192 &&  k)) ===  d[2] <=  e) begin w0 = $signed(s3[1:0] <=  g[d[2:0] +: 2]); w0 =  f %  7; end else begin w0[31] += 6; end end end end end default ; endcase w0 <<= a ~^  /* x */ $unsigned(2'b0); end
  always @(posedge clk) q0 <= w0;
  reg signed [7:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else r1[3:1] <=  20'(b) *  d;
  always @(posedge clk) q1 <= r1;
  logic [2:0] w2; always @* begin w2 = r1 <  w0[32:2] <<<  6; casex ({a, b}) 3'd6, 0: begin begin if ((s3[1:1] /  // y + z
  8? w2 :  f *  r1[0]) |  h ^ 	w0) begin w2[1:0] =  r1[6:4] |  s3[1:1]; w2 =  (w0 &&  k) >  (- w2[1:0] ? b :  k ~^  a); end end begin if (| a) begin w2 *= {PU, h} ^  PN >>>  7; end else begin begin if (- (k *  b)? e[3:3] /* x */ :	 s3 /  4'sd5) begin w2 =  (w0 == 
-	r1) <  c[2:2]; w2 =
 w2[0] -  f; end end end end end 2'b00: begin w2 =  (d >>>  5 ==  h) >>>  (b	>>>  'h4) +  9'sh1b5; begin begin w2 &= a <  h
===  $signed(PN); end casex (c) -3: begin w2[2:2] >>>= (32'd41683337
      <=  h ==  a)
      -  (h <<<  s3[1] /* x */ ||  a); end 4'd6: begin w2 =  a +  c +  (d |  c); w2 &= (0 ? a +  w0 :
 $unsigned(r1)) +  h; end 4'b11x1: begin w2 =  {1{e[3:3]}} ? b ? b :  r1 :  w0; w2[2:1] |= 9'sh83; end 4'bxx?x: begin w2 = // y + z
   8'b11101110; end default: begin w2 |= - (e ? w0 :  g) |  g[14]; end endcase case ({a, b}) default: begin w2 =  {PS, w0}; w2 += 9'(b); end 2'd0: begin w2 =   {3'(9'sh1b6 -  h[a +: 3]), w0} <<  0; end endcase end end default: begin w2 =  ~& (b !=  e ||  w0); w2 =  ({h, g} ===  b)>>> 	4; end endcase end
  always @(posedge clk) q2 <= w2;
  logic [31:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 0; else r3 <=  f0(k ~^  // y + z
  (b ||  w2), (e[1] >=  w0)
<<<  3);
  always @(posedge clk) q3 <= r3;
endmodule
