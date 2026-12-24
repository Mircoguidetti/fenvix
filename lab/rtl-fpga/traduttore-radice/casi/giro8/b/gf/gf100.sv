module gf100(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [0:0] q1, output reg [0:0] q2, output reg [3:0] q3, output [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic signed [0:0] t0_0 = ($unsigned(k[33:28]) ~^  s3[0:0]) -  (a !=  (h[d[2:0] +: 2] ||  k[33])); begin if (e >>  2 >> 
      8 != 
(b &&  t0_0)) begin casex (c) 4'b1010: begin t0_0 =  c -  (h >  c[0:0]); t0_0 <<<= ~^ (^ c); end default: begin t0_0 =  {b, 7'('h7 |  g), s3} ^~  (b
^~  d[2]); case (e[1:0] + 1) 4: begin t0_0 =  t0_0; end 0: begin t0_0 =  f[6] ^  // y + z
  k; end 3: begin t0_0 =  4'((e[7:5] &  t0_0) /  4'sd5); t0_0 =  g /  4 ^~  f; end endcase end endcase begin if (h[27]) begin begin if (c +  {f[7:6]} <<  6) begin t0_0 |= e; end end end else begin begin if (k // y + z
  ~^  g) begin t0_0 >>= b ||  a; end else begin t0_0 =  8'shed >>  8 >>>  5; end end case (d[7:5])  4'd12, 0: begin t0_0 -= h ===  $signed(f); end 3'd5: begin t0_0 >>>= t0_0
<  h; t0_0 = /* x */  | ((1 &&  d) *  a); end 3'd7: begin t0_0 ^= d; end endcase end end end else begin casex (s3) 3'b0??: begin begin if (t0_0) begin t0_0 =  & $signed(g) /  16; end end end 3'bxx?: begin begin if (9'(s3 |  f[c +: 1]) >  (h <=  e)) begin t0_0 =  {1{PU}} *  (t0_0 <<  (g ===  s3)); end else begin t0_0 =  {10'(d // y + z
  ==  b)}; t0_0 =  signed'($unsigned(a <=  c[c[1:0]])); end end end -3: begin begin if (f ~^  (t0_0 ^  k) >  c[0] >>  7) begin t0_0 = /* x */  5'b10101 <  s3; end else begin t0_0 =  k; end end end default ; endcase end end t0_0 += d[0]; t0_0 =  & e
      ||  e; q0 <= d[7:5] ? e :  - 8'sh2e ; end
  always @(posedge clk) begin : b1 automatic logic [15:0] t1_0 = d[6:5]; t1_0 >>= e ? t1_0 ^  (a ~^  /* x */ k) :  k
      ||  e; t1_0[14:14] =  (a
      &&  g) >>>  8; t1_0 =  (s3[1:1] ? h : // y + z
   g[14]) >>  8; begin if ({t1_0} >>>  b) begin begin if (a <  ~^ h >  (c <  s3[2:2] !=  (PN ? k : /* x */  t1_0))) begin case ({a, b}) -1: begin t1_0 =  $signed(b); end default: begin t1_0 = /* x */  h *  k ^ (e >>>  6) *  (t1_0[8:5] ? s3 :  f); t1_0 =  - ((t1_0 <<  e) - 
      d); end endcase end else begin t1_0 >>>= unsigned'(b); end end t1_0 |= (s3[2] ? f /* x */ :
 h) >>>  (PU && ^ h); end else begin case (d[7:5])  2: begin t1_0[10:9] =  g; end 4'd8, 0: begin t1_0[7:0] =  unsigned'(f >=  c); end 5: begin begin if ({PU, h, 3'(f[1:0])}) begin t1_0[13] =  c; t1_0[1] &= b /  5 <=  ('1 ^~  16'd56693) &&  h[s3 +: 1]; end end t1_0[5] =  (h ===  a) -  (a
-  /* x */ e ||  f); end 3'd0: begin t1_0[7] =  (d >>  6) +  ((c ? s3 :  t1_0) ? 9'(g) :  13); t1_0 =
       k[38:37] %  5*  {4{s3}}; end endcase begin if ({PU, h} === 
      (t1_0 &&  8'shb1
      ==  c)) begin t1_0 =  (e /* x */ ~^  h) <  a; end else begin t1_0 =  +  (b ? s3[1:0] %  4  :  c |  s3); end end end end q1 <= (e  ^~  a !=  20) +  ('hf8 ? int'(k)
:  e) ; end
  always @(negedge clk) q2 <= ~^ s3;
  integer r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else r3 <=  7;
  always @(posedge clk) q3 <= r3;
  wire [35:0] w4 = $signed(r3[d[2:0] +: 1] >>>  5);
  assign q4 = f[a +: 3] <<<  g;
endmodule
