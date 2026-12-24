module gf1042(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [63:0] q1, output reg [3:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input signed [7:0] y); reg [4:0] t; t = byte'(b); t =  g; if (3'd6 !=  (s3  ^~  e)) return c >>  9 ||  c ? {s3} :  33'shdb94c579; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = {2'(b), PS}; automatic logic signed [69:0] t0_1 = f ^  (g
^~  e[7:5] <<<  1); automatic logic [0:0] t0_2 = b ? (c &  s3) * 	f0(PU, b) :  s3 !=  s3[1] >>  // y + z
  2; t0_0[2] =  $unsigned(b ? a :
       t0_2 >  16'shda16); begin if (PS >=  t0_1 |  33'd712603788 <<<  8) begin begin if (t0_1 ~^ 
      PI) begin t0_0 =  ^	t0_2; case ({a, b}) 3'd0, 2: begin t0_1 <<<= t0_2  <=  '1; end -3: begin t0_1 <<= 7 >=  9'(f) ||   b +  (e
? k :  5'd26); t0_1 =  k <=  (t0_0 ^  /* x */ t0_1 ~^  a); end 3'd2, 3: begin t0_2 =  ~^ t0_1 -  (f // y + z
  <=  {PU}); t0_2 =   20'(t0_0 ? b :  d); end 3'd2, 0: begin t0_1[65:48] =  b; t0_0 ^= ^ $signed(t0_0) ? e &  t0_0 :
       b; end default: begin t0_0 ^= t0_0; t0_2 =  f ~^  s3 |   t0_2 *  PU <=  e <<  2; end endcase end else begin t0_0 =  {PS, d, 9'(e[4:2])}; end end end else begin t0_0[2:2] += ~& (5 ===  e) *  (b >=  s3[2:1] *  b); end end begin begin if (b) begin t0_0[2:2] =  (k <<  6) /  1; end else begin begin t0_1 <<= ~
9'(f <=  c); end t0_0 =  t0_0 /  5'd9 ===  (g ? f :	 '1); end end end t0_2 =
       {c[0], PU, t0_2} *  s3; q0 <= 5'b1111 %  7 ; end
  reg signed [47:0] w1; always @(*) begin w1 = k[34:32] ? (g ~^  b) <  c :  c[2:0]; w1 =  c <<<  {d, PU}; end
  always @(posedge clk) q1 <= w1;
  reg [15:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]][7:0] <= ^ (^ k) +  ~& s3; q2 <= m2[c[2:0]] >>> 1; end
  always @(posedge clk) begin : b3 automatic logic signed [11:0] t3_0 = a <=  d; t3_0 =  ! f
      ? c :  h *  t3_0; t3_0[8:1] <<= {b, w1[45:29]}; begin casex (c[1:0]) 2'bx0: begin begin if (d) begin t3_0[0] = // y + z
   ({e, d} ? g[9:3] >  g :  e && 
b) -  d; end end end -2: begin t3_0[8:7] ^= f0(~^ (w1[29:9] ^  t3_0), w1[c +: 3]); end 2'b01: begin t3_0[11:11] <<= f0(unsigned'(f0(e, h)), e[a +: 4]); end 2'b11: begin t3_0 =  f[c +: 4] >>>  0; t3_0[1] <<<= $signed(f) ^  $signed(18 >>>  7); end endcase case (s3) default: begin t3_0 =  + (b &  k); begin if (k[39:37]) begin t3_0 =  g ||  w1[a +: 4]; end else begin t3_0[4] = $signed(e[d[7:5]])| 
      b >  32'd3715734572; end end end 7: begin t3_0 |= d[a +: 3] ? d /* x */ ? w1 // y + z
  :  ~ e[3:2] :  f0(t3_0, f |  18); end 2: begin begin t3_0 =  {s3}; t3_0 += ((f | 	a) ==  a) +  (f ? f ^~  s3 :  33'b1000000101011000100110101110011); end t3_0 =  (+ 18 ||  k) ~^  a; end endcase casex (e[1:0] + 1) 4: begin begin if (((13 // y + z
  ? f[12:12] :  f) ^~ 	a) >= - 20) begin t3_0[c[1:0] +: 1] &= $unsigned(d); end else begin t3_0[1] = /* x */  f
- 
      ((t3_0[a +: 1] ? d :  c) >>>  (b ^~  g)); end end end 3: begin begin t3_0 += d; end begin if (~| signed'(s3)) begin t3_0[9:7] =  c &  a // y + z
  <  g; t3_0 =  g; end else begin t3_0[8:8] <<<= b <<<  2 ? g :  {4{f[d[2:0] +: 1]}}; end end end default ; endcase end t3_0[d[1:0] +: 1] =  {5'(b), d, 1'(g &&  (h &&  a))}; q3 <= f0(t3_0, {s3, PS} %  5) ; end
endmodule
