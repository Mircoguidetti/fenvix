module gf2034(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg signed [32:0] q1, output reg [0:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input signed [2:0] y); reg signed [4:0] t; t = ~ g; t =  ~^
      t[4:4]; begin if (33'd5101145124 /  5'd9 ^  y[2:2] <<<  (b ? s3 :  b)) begin begin if (9'($signed(b) ^~  t)) begin begin if (c[3]) begin t >>= ~ (c[2:0]
      >>  (b >= y)); end else begin t <<<= ((y[1:1] ? a :   e) ^   s3) %  3; t =  (e[s3 +: 1] <  g) >>  k >  (y ||  9'd422); end end end else begin t =  h ==  a; begin if (f ==  int'(g)) begin t =  (c |  g) ===  (x ? c[2:0]	:  k
&  g[14:3]); t -= {PS, PU}; end end end end end end t[1:0] &= (h !=  /* x */ b) >  (0 === s3); if (c !=  10) return t ? c :  e[6]; return t; endfunction
  reg signed [3:0] m0 [0:7]; always @(posedge clk) begin if (b <<<  7 ^  g[11:9]) m0[d[2:0]] <= & 'h2b; q0 <= m0[c[2:0]] ; end
  t5 r1 = 1;
  always @(posedge clk) begin r1[3] <=  g; q1 <= r1 + 1; end
  always @(posedge clk) begin : b2 automatic t5 t2_0 = (c[0] ? r1[4:1] :  8'sh79) <<<  s3[2:1]; automatic shortint t2_1 = (9'sh109	? 6 %  8
:  g[8]) ^~ 
      f[d[2:0] +: 2] *  s3; automatic shortint t2_2 = a <  k; t2_2 =  $unsigned(1); t2_1 >>= {4{k}}; q2 <= ('hcb &  /* x */ h[28]) <  b ? d // y + z
  << 	9 :  h ; end
  always @(posedge clk) begin : b3 automatic logic [2:0] t3_0 = a ===  h |  3'sh5 <<<  | c[2:2]; casez (e[1:0] + 1) default: begin case (e[1:0] + 1) 0: begin t3_0 ^= s3[1]; end 4: begin t3_0[2:1] <<= t3_0 /  8	? h> 
1'd1 :  r1; end 3: begin begin if ((k ? c :  g[14:5] ? d :  e) ^  k[32]) begin t3_0 >>= h ||  (r1 ? '1 :  e) <  s3; t3_0 =  8'sh9c %  5'd9; end end t3_0 =  {k}; end 4: begin case (e[1:0] + 1) 1: begin t3_0 =  d -  a <<<  3; end default: begin t3_0 <<= {PS, f, c} ~^  k; t3_0 |= ('1 <=  h) <<<   1; end endcase case (d[7:5]) 5: begin t3_0 |= r1  &  f[7:0]; end 3: begin t3_0 =  ~ r1[4:4] ^  f[12:6]; t3_0 |= d[6:4] /  5 *  (12 *  c); end 3'd2: begin t3_0 =  h[27:10]; t3_0 =  b <  a; end default: begin t3_0 *= ^ d; end endcase end endcase end 4: begin t3_0 =  ~| s3 >   0; casex (c) 4'b101x: begin t3_0[1:1] =  9 &  c; t3_0[2] ^= c +  $unsigned(4'(g)); end 4'b?0x?: begin t3_0 =
 k; t3_0 ^= (t3_0 ? c :  33'd2355045589) ||  c; end 4'b00xx: begin case (c) default: begin t3_0 =  r1[4:4] /* x */ -  ((8'b11010110 &&  18) <<<  4); t3_0 =  $signed(b); end 5'd6, 1: begin t3_0 =   k[a +: 4]; t3_0 >>>= f[6]
? r1 <<<  9
      :  $signed(f) >  (f < 
      a); end 5'd20, 1: begin t3_0[2:2] <<= ~& (2'd2 ^  k[d[2:0] +: 3]); end 4: begin t3_0 =  (f ? f :  e[a +: 2]) /  1  <<  8; t3_0 =  t3_0 ~^  t3_0[2:2]; end 0: begin t3_0 =
 a; end endcase t3_0 =  c *  e[5:4] +  ! a
? (k
      ? d :  h) ^~  c :  c < 	r1 >  k[30:11]; end default: begin begin if (f0(f, f[a +: 4])) begin t3_0[2] =  t3_0; t3_0 =  (g ||  a ||  h) ==  b; end end end endcase end 4: begin begin case (c[1:0]) 2'd1: begin t3_0[2:2] =  (t3_0 ? + h
:  '0 >>>  9) >>>  k[c +: 4] + (k ||  t3_0[2:1]); t3_0[2:1] =  {4'(h ==  d)}; end -2: begin t3_0 <<= signed'(g[s3 +: 2]>>  1) %  4'sd5; t3_0 =  ((k |  b) <<<  2) /  7; end -2: begin t3_0[0] = /* x */  f0(| b, d[4:1]) ? h[26:16] :  $unsigned(k[33:14] ^~  r1); end 2'd2: begin t3_0[1] =  s3[0]; end default: begin t3_0 -= $signed(h) /  5'd9 /  4'sd5; t3_0[2] =  g; end endcase end t3_0 =  $unsigned(b); end 4: begin t3_0[2:1] =  ~ (s3
      -  b); end 2: begin t3_0[2:2] = ((d |  c[2:2]) <=  a) /* x */ <<  7; t3_0 =  {b, k} /  3'sd2; end endcase t3_0 =  5'd22; t3_0 =  $signed(t3_0) >  c // y + z
  &  f; q3 <= h[17:12] ; end
endmodule
