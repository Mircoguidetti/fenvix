module gf2041(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg [31:0] q1, output reg signed [31:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input [7:0] y); reg [8:0] t; t = unsigned'(g); t =  'h45f8c57c; begin if (20 & 
      b) begin case (e[1:0] + 1) 2: begin begin if (signed'(h[17] /* x */ ? a /* x */ :  k[37:35])) begin t =  9'(k) ===  /* x */ (9'd110 ===  y) %  4; end end case (c) 4'd10: begin t >>>= ({f, x} ? t :  t ? s3
:  f) ===  18; t[5:4] =  (e ^ 
      k[32:13] ^~  k[d[2:0] +: 3]) /   3; end 5'd18, 1: begin t =  x <=  k ? b :  ~ // y + z
  a +  'h6; t[2] =   ~^ g; end 5'd12, 1: begin t =	 (h !=  k) +  b
      &&  f &  h; t[5:4] >>>= b; end endcase end 0: begin begin if (20'($signed(x[5]))) begin t[8:2] += ^ c[2] !=  (k[30:21] >  c) >>  1; t &= (9 !=  b + 	e) /* x */ >=  k[0]; end end t =  t *  $signed(d) ==  ~ (b <  e); end default: begin begin t <<= e[7:0] <=  'hc7; t[c[1:0] +: 3] <<<= $unsigned(d /  4 |  /* x */ 33'd7383462651); end end endcase end end casez (e[1:0] + 1) 4: begin casex (d[7:5]) -2: begin begin if (s3) begin t[6:5] |= unsigned'(| s3[2:0]); end end end 3'b0xx: begin t =  y ~^  y >=   g; end default ; endcase end 4: begin t =  'hcb *  ! f >>  6; t =  {3{e}}; end 4: begin casez ({a, b}) 2'b10: begin begin t[8:6] =  | ((s3 |  s3)>>  5); t[2] =  (s3 +  (t[a +: 2] ? g : /* x */  4'b111)) /* x */ *  ((f <=  k) >>>  7); end casez (s3) 3'b111: begin t[8:3] =  ! c[3]; end default: begin t =  $unsigned(e ||  s3); end endcase end 2'd1: begin t[7] <<= (x >>>  2) %  5 ^  (h[a +: 2] <  a) + 
      'h4; t =  $signed((b +  9'b101010111) *  (y ~^  x)); end 2'b10: begin begin if (b ~^  y <  2 == 
      $signed(4'd14)) begin t &= 9'(c) >>>  5 >= 
(d <  (y[1:0] // y + z
  &  b)); end else begin t[8:6] |= {3{b}}; end end t[5] =   h /  7; end 2'b01: begin t[d[1:0] +: 4] -= g; end default: begin begin if (! h) begin t >>>= {g, PS}; end end begin if (k) begin t =  (| h ? 3'sh5
      :  s3) ? a :  'h14fd9373; t[c[1:0] +: 3] =  9'('h3)	+  (f[c +: 3] ? c :  x) === 	~| (s3 <=  a); end end end endcase end default: begin t =  a ^  f; end endcase if (x) return 'h5fcb959c +  11 ? 'h2 :  {k, t[7:5], PU} >>  7; return t; endfunction
  function automatic signed [9:0] f1(input [10:0] x, input signed [2:0] y); reg signed [4:0] t; t = {s3, PS, x}; t[1:1] =  t &  ~^ (k ^~  d); t =  (t !=  k) %  5; f1 = d; endfunction
  reg [2:0] r0;
  always @(posedge clk) begin r0 <=  ~&8  &  & (g[13:5]/  8); q0 <= r0 ; end
  integer r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else r1 <=  c[c[1:0]];
  always @(posedge clk) q1 <= r1;
  reg [15:0] m2 [0:7]; always @(posedge clk) begin m2[g[10:8]] <= (3'sh3 ^  r0) &  | (r1[22:6] &&  2'b0); q2 <= m2[h[2:0]] * d; end
  always @(posedge clk) begin : b3 automatic logic [11:0] t3_0 = (r0 ? 9'sh91 :  c[1:0]) >  ('h3 ^  $unsigned(r1)); automatic logic [30:0] t3_1 = g &&  ~& s3 // y + z
  ===  (r0 ^  14); t3_0 =  t3_1 &  a &  5'd16
      ? h :  k[d[2:0] +: 2]; t3_0[c[1:0] +: 2] =  $signed(d-  a); begin if ({h[d[2:0] +: 2], d[7:7]}) begin t3_1[16:11] >>>= f &&  k[a +: 2]; t3_1 =  f[s3 +: 2] ~^  r0[2:2]; end else begin begin if ({t3_1, b, s3[1:0]} /* x */ >>>  1) begin begin if ((| t3_1[a +: 1] ? 7 %  7 :  d)	||  r0[0] >>>  /* x */ 7) begin t3_0 =  (b >=  t3_0) /* x */ <<<  6; t3_0 =  (g[15:15] === 
'h7a6a517a) *  b >>>  8; end else begin t3_1 -= h; t3_1[26] =  (h ===  g[11:2] ||  $signed(t3_0)) <<<  $signed(d); end end begin if ((s3 |  g)&  (c[3:2] <<<  1	^  8'd130)) begin t3_0 *= (b ? t3_0[a +: 3] :  h ~^  t3_0) *  t3_1; end else begin t3_0[2] =  + 16'b1011110000111001; end end end else begin case ({a, b}) 2'd2: begin t3_1 <<= $signed(4'b11); end 7: begin t3_0[11:9] =  r0 <  (20'(b) <=  d); end 3'd6, 0: begin t3_1 =  $signed((c &&  k) >>>  1); end 1: begin t3_0 =   t3_1[d[2:0] +: 4]; end default: begin t3_0 =  d ^~  e >>>  1; end endcase begin if (f1(r1, r1[d[4:0]] ~^  + a)) begin t3_1[28:1] =  a *  (h[d[4:0]] ? r1 :  t3_1) &&  (a >=  c[3]) <<<  8'd116 -  r1; end else begin t3_1 |= ~^ (| signed'(8)); t3_1[28:28] <<= r0; end end end end end end t3_0 =  ! $signed(t3_0); q3 <= (e ~^  s3) &  4'sh9 ? k[15] :  b ; end
endmodule
