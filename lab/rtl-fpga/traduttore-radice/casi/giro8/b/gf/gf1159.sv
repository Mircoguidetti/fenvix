module gf1159(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [32:0] q1, output reg signed [31:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input [7:0] y); reg [8:0] t; t = a !=  c ==  {g, a, PS}; t[c[1:0] +: 2] =   g
      + + (e[d[7:5]] ~^  k); t[4:0] =  (b &  c)	%  2; t[6:3] =  + // y + z
  ((c &  c[c[1:0]]) -  k); f0 = {PS, t}; endfunction
  function automatic signed [9:0] f1(input signed [7:0] x, input [7:0] y); reg signed [15:0] t; t = a +  (t[13:4]~^  h  ? x  <<<  a	:  a); t[10] -= $unsigned({x[7:1], e[d[7:5]]} // y + z
  *  (y[6:4] &  y[1])); if ((e||  3'b101 ? $signed(h)  :   c) <=  (x[7:7] >=  $signed('1))) return (b &  e) !=  x <=  d >=  ~|  a; return t; endfunction
  reg [47:0] r0;
  always @(posedge clk) begin r0 <=  {g} ~^  d; q0 <= r0 ; end
  reg signed [6:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PS; else casex (c) 5'd23, 0: begin casez ({a, b}) 2'b??: begin casez ({a, b}) 2'd0: begin r1 <=  h; end 2'b?1: begin r1[6] <=  d  ? k[30:23] :  d >  e[a +: 2] ^~  s3[1:1]; end 5: begin r1 <=  (k %  7 /* x */ &  b) <=  s3; r1 <= + (g/  // y + z
  1); end endcase casez (e[1:0] + 1) 0: begin r1[3:0] <=  20'($signed(f)); end endcase end default: begin begin r1 <=  + f ? {c, a} :  g; r1 <=  f < h	/  5'd9; end end endcase end -3: begin r1 <=  f1(k, h) /* x */ >=  c >=  g
+  r0; r1[6:6] <=  ~ f0(b *  d[s3], ! b); end default: begin begin if ((r0 & 
      c[2]) !=  'h33) begin casex (e[1:0] + 1) 3: begin r1 <=  (s3 ^  s3) /  3'sd2 ^~  b; end default ; endcase case (d[7:5]) -2: begin r1 <=  14 ===  (f[d[2:0] +: 1] // y + z
  ===  b) ? 12 ? r0!=  e :  s3 <<<  0 :
 | f < {2{PS}}; end -3: begin r1 <=	 3'sh2	<  f; r1 <=  a |  d< 
33'sha450eb0e /  1; end 3: begin r1[5:0] <=  e | 	{a}; r1 <=  $unsigned(h) <=  a; end 7: begin r1[0] <=	 ($signed(k[d[2:0] +: 3]) ? e:  f // y + z
  <  33'b101001011000110000000011001101001) &  (r0[45:37] ^~  /* x */ f); r1 <=  (& c ===  a) >= 
      c >>>  e; end default ; endcase end else begin r1[6:6] <=  (s3[2:2] ? c :  c) ^  (e ? b >  e[s3 +: 3] :  k); end end case (c) 4'd12: begin begin if ((unsigned'(a) &&  f %  1) <<  5) begin r1 <=  h |  b; end else begin r1 <=  10; end end begin if (c *  c) begin r1 <=  ~| (8 -  a); end else begin r1 <=  s3[0] ? 16'b1000001000110001 :  f1(PN, h >  b); r1[2] <=  ~& {c}; end end end default: begin r1 <= {PS}; casex (d[7:5]) 3'bx??: begin r1 <= /* x */  $unsigned(a) ||  b +  k /* x */ <=  {1'(g), b}; end default: begin r1[4:3] <=  8'b10000111 >>>   2; r1[6:6] <=  r0; end endcase end endcase end endcase
  always @(posedge clk) q1 <= r1;
  logic [7:0] r2;
  always @(posedge clk) begin case (c[1:0]) 6: begin r2 <= /* x */  a; end 2'd3: begin r2 <=  a >  (a ===  ~ r0); end 3'd6, 1: begin r2 <=
       (b >=  k) >>  3 >  (b ||  s3[2:0]); begin if ((a ? 2'sh0 :
 a) ? ~ k :  ~& 16'd19127) begin begin r2 <=  ((k[39:18]  ||  PU) ^  k) /  16; end r2 <=  & (k[28:15] &  g); end else begin r2 <=  b +  ! (r1	? 3 :  b); begin if ({PU} |  ((h[15] ? b
:  r1[5:5]) ? c[c[1:0]] ? k :  h : /* x */  r1)) begin r2 <=  'hff1ebc3; end else begin r2 <=  ('0 <  a &  'h4ba2b7a2) * k[37]; end end end end end default: begin r2 <=  {5'(k
!=  r1[6:0])}; end endcase q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic logic [0:0] t3_0 = h %  2 ? k <  s3 // y + z
  :  r1; automatic logic signed [6:0] t3_1 = 5'd4 ===  h *  d; t3_0 =  f <<  3 ? k :	 r2 %  5; t3_0 =  f |  (t3_1	|| 
      r0) ^  (h ? g :  g); q3 <= t3_1 ^~  g ^  ($signed(s3) ? f :  t3_0) ; end
endmodule
