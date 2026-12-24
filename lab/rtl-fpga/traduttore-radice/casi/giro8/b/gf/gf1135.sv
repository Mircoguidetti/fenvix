module gf1135(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg [0:0] q1, output reg [0:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input signed [7:0] y); reg signed [15:0] t; t = $signed(x[a +: 2] >=  a &  $signed(g)); t[c[1:0] +: 1] =  a *  d<=  (x[7:2] <=  b) |  t[14:11]; t |= (g ||  b >>  3) |  c
      << 	y; begin t =  (c /  8 ? g[10:0] + 	'1 :  a) |  y >=  (t >  d); end f0 = y
<=  1 ^ 	e[0] >=   s3 ^  k
>>  1; endfunction
  function automatic signed [7:0] f1(input signed [3:0] x, input [7:0] y); reg signed [8:0] t; t = (h >=  b) <<<  9; t =  b >=  'h4ec4ae0f &&  t; case (d[7:5]) default: begin t <<= (y <=  PI /* x */ <<<  1) <<<  k; end 3'd2: begin begin if ($unsigned(c) <<<  1) begin t ^= ~| (t[a +: 1] |  t) ||  (c <=  /* x */ t ||  a ~^  'h4); begin if ({f, y, PU} !=  ((b &&  8'd234) === d)) begin t =  | int'(f[10:6]); end end end else begin case (s3) 3'd6: begin t =  a ~^  c; end -2: begin t[8:2] ^= 2'd0 >>>  2; end 4'd15, 2: begin t =  g  ==  g /  5; t =  d; end 4'd15, 1: begin t -= b ^  g; t &= ~& h[26:21]; end endcase end end t =  b; end 3'd3: begin t =  c |  h !=  // y + z
  t ||  (f ==  t[7:6]) +  s3; end -1: begin t += ! (2'sh1 ||  d) /* x */ >=  ! d; end endcase f1 = c <=  e[2:2] ^~  /* x */ 1'd0; endfunction
  reg [3:0] m0 [0:7]; always @(posedge clk) begin m0[c[2:0]] <= k[s3 +: 1] ? c |  b :  b; q0 <= m0[h[2:0]] + e; end
  always @(posedge clk) begin : b1 automatic logic [3:0] t1_0 = k[s3 +: 4] /  4'sd5 /* x */ !=  b ~^  s3[1:1]; automatic logic signed [30:0] t1_1 = d; begin if (4'(g ===  s3[2:2] -  16'shb92c)) begin t1_1 =  9'(b)
      ? a >=  signed'(a) :  g; end else begin begin if (3'd7 >  (a &&  h)) begin t1_1 =  b; end else begin begin t1_1 =  a ===  f[9]; end end end begin if ($unsigned(t1_1) %  2) begin case (e[1:0] + 1) 3: begin t1_0[2:1] =
 ~| c +  /* x */ b ? {10'(c), k, c} &&  (e &&  h) :  $unsigned(a *  d); t1_1[25:20] =  t5'(f1(t1_1[11], t1_0[c[1:0]])) >>  (k[38:38] <  k) -  {d, h}; end 3: begin t1_1[d[1:0] +: 4] =  {PS, h[a +: 3], 10'(~& (4'd15 ||  t1_1))}; end 1: begin t1_0 >>= 'h3a + 
      (a // y + z
  +  (t1_0 == s3)); end default: begin t1_1[19:5] += a; t1_0 >>= f0($signed('0), h) / 
      4'sd5; end endcase t1_1 &= ((f == 
      t1_1[27:20]) <  d)
      <<  3; end else begin case (d[7:5]) -1: begin t1_1 =  (t1_0[2]  ^  f[d[2:0] +: 4]) <=  h[d[4:0]] %  3'sd2; t1_0 =  c[3:0] ? f0(16, c)  +  {h} :  f0(19, f[2] <<< t1_1[30:30]); end -2: begin t1_0 ^= ((e ? h :  b) <<<   f0(c, b)) *  (h >  /* x */ d); end -2: begin t1_0 =  4 +  (h
      ? $unsigned(e) :  h <<  t1_1); end 0: begin t1_0 =   16'd44052 + 
t1_1; t1_1[29:4] =  (f[s3 +: 4] ? t1_0 :  5'd27) ==  h[14] ^   t1_0[3:0] <<<  0; end default: begin t1_0[1:1] += f0('h6223779b, c /* x */ >>  e); t1_0 =  ~ t1_0; end endcase end end end end begin t1_0 =  f0(t1_1 >  {c, d, PU}, t1_0[2] &  f); begin t1_0 = // y + z
   32'shdae88e5f !=  k[29:25]; t1_0[3:2] =  e *  e ===  // y + z
  ((f ? t1_1[12:4] :  b) ===  & 'h6); end end t1_1 =
 b *  g; t1_1[7:5] =  t1_0 /  8 !=  (h ? d[6:6] >=   b :  t1_1); q1 <= g[11:6] /   3 ; end
  reg [11:0] r2 = 0;
  always @(posedge clk) begin begin case (d[7:5]) 4'd0, 3: begin r2 <=  {PU, PU, 8'(^ (^ g))}; end -1: begin begin if (s3 %  3'sd2 !=  + b ^  g >>>  4) begin r2 <=  (d << d !=  c) % 8; r2 <=   ! $signed(c[0]); end end end 3'd2: begin r2[10:7] <=  ~& h[g[4:0]]; begin if (s3) begin r2 <=  s3 ^~  e; r2 <=  g ===  h[12:6]; end end end default: begin case (c[1:0]) -2: begin r2[4] <=  ((c |  f) ==  ~& b) %  4; end default: begin r2 <=  s3 >>  7; r2 <=  {e, g, 4'({PU, 2'(c *  'h2f), 5'(s3)})}; end endcase r2[11:8] <=  $signed($unsigned(c)); end endcase r2[0] <=  (k[s3 +: 4] && (g[10:9] ? e :  e)) &  int'(b); begin r2[8:8] <=  - (~ f) * (h ? 5 :  k &  c); end end q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic logic signed [47:0] t3_0 = b & k; begin if (s3  >=  + unsigned'(a)) begin begin if ($signed(h)) begin begin if ($unsigned(g) ? $unsigned(a) :  'h18dfe344) begin t3_0 =  ((b ~^  e[c[2:0]]) &  (f ? 5'sh6 :  t3_0)) ==  k[34:21] %  2; end else begin t3_0 =  6; t3_0[d[1:0] +: 3] =   b; end end t3_0[21] &= ~^ {g[1], s3}; end else begin t3_0[25:24] =  k
+  (c ||  e); end end t3_0 =  s3[2:1]; end else begin t3_0 =  k >>  3 >=  (t3_0	>  r2); end end t3_0 =  {PS, PS}; begin if ($unsigned((d ^  e[2:1]) %  8)) begin t3_0[45:35] =  h; end else begin begin if (a) begin begin if (b  <  (16'sh6d62 == 	(g==  s3))) begin t3_0 =  b ? s3 &&  4'sh1 ? b *  32'd3496672163 :  s3 :  b >=  '0; t3_0 += $unsigned(f[s3 +: 4] >>  6); end else begin t3_0[11:9] =  ~^ 20'(s3[2:1] ==  a); end end end else begin t3_0 =  (a |  r2) !=  (k &  t3_0[d[2:0] +: 4] - 
      b); end end end end q3 <= c ; end
endmodule
