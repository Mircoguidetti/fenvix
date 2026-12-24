module gf1111_c3 #(parameter N = 3, parameter signed [5:0] K = -12) (input clk, input [3:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y >>> 1;
endmodule
module gf1111(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [63:0] q1, output reg [0:0] q2, output [6:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input signed [7:0] y); reg [4:0] t; t = ~& (g
      ? & e :  e); begin t ^= ~& (f[8] &  s3[2:1]) ? $unsigned(b) :  b; end if (c) return (t ? c :  f) <  g // y + z
  >=  (a <=  (b ? k[36:7] :  f[4])); return t; endfunction
  function automatic [7:0] f1(input [10:0] x, input [7:0] y); reg signed [15:0] t; t = (k ? d :  d) >>  x ===  // y + z
  (d ||  33'sh3fe68578 == 
      x[10:10]); t =  ^ g[c]; if ($signed(& g[5] |  c != 	d)) return t; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [69:0] t0_0 = {PS, f[12:12]}; automatic logic [6:0] t0_1 = {c, f, PU}; automatic logic signed [6:0] t0_2 = c ||  c
>>> s3[2:2]; t0_1 =  t0_1 +  t0_1; case (e[1:0] + 1) 3: begin case (d[7:5]) default: begin t0_0[0] =  ~ d[0] *  (t0_1 !=  a); end -1: begin casez (d[7:5]) 3'b010: begin t0_0 =  f1(b <<<  0, b); t0_2 >>= e &  c[3:2] <<< 1 |  t0_1[4:2]; end endcase end 1: begin t0_0 *= f +  (a /* x */ ^  5'b10011 >=  g[d[2:0] +: 4]); casex ({a, b}) default: begin t0_1[6:5] ^= + t0_2
      >>> 
      7 >>>  // y + z
  6; end 2'bx1: begin t0_2[6:3] &= {1{t0_2}} ^  8; t0_2 =  11 ? {d[c +: 3], t0_0} :  k[37:13]; end 2'b0?: begin t0_1 =  f[6:4] ? 8'sh99 :  (c && 
t0_2) ^  d; end 2'b1x: begin t0_0 =  ^ (g[d[3:0]] // y + z
  &&   f0(g, t0_1)); t0_2 =  b; end endcase end 4'd3, 2: begin t0_2[6:5] =
 e; end endcase begin if ({d, b, PU}) begin t0_0 =  $signed(t0_2) +  10; end else begin begin if (s3 ==  k[27:20]) begin t0_2[4:1] =	 $unsigned(c /  8); end end begin if ($unsigned(b ===  g) *  b) begin t0_0[36] =  int'(~^ e &&  t0_0); end else begin t0_2 >>>= 4'(k /* x */ >>  8); t0_0[24:16] = 20'('h6); end end end end end 3: begin begin if ((int'(f[d[2:0] +: 2]) ||  b) != ($signed(f) |  /* x */ f[1])) begin begin t0_0 =  ~^ (g %  1
      ||  s3); t0_0 &= 3'd1  >  f ^~  // y + z
  t0_2; end casez (c) 5'd22, 1: begin t0_1[2:2] >>= $unsigned((c ? t0_1 :  b) >=  d); end default: begin t0_2 =  k; end endcase end end t0_1 =  (f0(g, t0_0) ^~  c) &  t0_1 <= 	a -  h; end 2: begin begin if ((c  >>  5) %  5) begin t0_0 =  8'sh40; t0_0[51:51] =  ~ (c >  // y + z
  d) <  d[a +: 4]; end end t0_2 += '1 ~^  t0_0[9:0]; end endcase begin if (f1(8'd59, d[1] /  8) >>>  // y + z
  0) begin t0_1[6:6] = + t0_2; end end q0 <= 6 %  7 /  1 ? 'h18b3ede5 /  4'sd5 &&  (8'd238 ? g :  e) :  !
      t0_1 ~^  c ; end
  reg [2:0] w1; always @(*) begin w1 = b *  s3 &  k[34:26] ? s3 :  + (c ^  8'd139); w1[0] <<<= f1(e <<<  7, a ^~  g[d[3:0]]) *  (d ? $signed(33'sh14a12a6ae) :  k[c +: 1]); end
  always @(posedge clk) q1 <= w1;
  byte w2; always @* begin w2 = a; w2[6:4] <<= | (k <=  {1'(h)}); begin if (k) begin begin if (e >=  (d -  0 ? w2 // y + z
  :  g)) begin case ({a, b}) 3'd7, 3: begin w2[d[1:0] +: 3] =  | (PS >=  e) ||  g >>  3; end default: begin w2 >>= c >>  3 ? (s3 /* x */ ^~ e) >=  ('h26 >=  w1) :  w1; w2[c[1:0] +: 3] ^= w2[c[2:0]] &  g[d[3:0]]; end endcase begin if (- d) begin w2[1] |= s3; end end end else begin w2 =  {7'(h)} >=  ~^ a; w2 =  1'd1; end end w2 &= {w2}; end else begin begin if (f[d[2:0] +: 3] ? d /  7 <=  signed'(h[6])  :   & (- 5)) begin w2 =  ^ (e	!=  c[2]) /* x */ ? c[1:1] :  k ||  w2; end else begin begin if (s3) begin w2 >>= (d[3] ==  PU) <<  2'd2; end end case (c[1:0]) default ; 2'd0: begin w2[7:7] =  (s3 ? d :  3) <<  2; w2 += a >>>  2; end 6: begin w2[7:1] =  c /  2 +  h[30] ? w2 *  (d ~^  /* x */ d) :  7 >>  4 &&  13; w2[1:1] >>>= h >>  3; end -2: begin w2[1:0] <<= c; w2 =  w2; end endcase end end begin if (w2) begin case (d[7:5]) 1: begin w2 =  (w1[2:1] <<  c ? s3[2:2]<<<  '1 :  w2 ? PN :  k) >  & k; end default: begin w2 <<<= {1{3'(d[d[2:0] +: 1]
      >>>  5 // y + z
  >>  (w1 ^ c))}}; w2 =  h[c +: 2]; end endcase end else begin begin if ((w1	>>>  b) +  a) begin w2 =  {1{g}} !=  a ||  h /* x */ <  32'sh305d55fc; w2 = ((w2[c[2:0]] &&  g) <  /* x */ ~ c) *  w1; end else begin w2 =  w1 +  (s3[1:1] ^~   s3) ? h ? - s3 :  !	c :  a; w2 <<<= b; end end end end end end end
  always @(posedge clk) q2 <= w2;
  wire [3:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf1111_c3 u3 (clk, ~ ({1{e}}  &&  e ~^  d[6:2]), b, z3, v3);
endmodule
