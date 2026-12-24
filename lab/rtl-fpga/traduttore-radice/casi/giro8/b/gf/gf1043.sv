module gf1043(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [12:0] q1, output reg [31:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic int unsigned t0_0 = g *  (15 &  c |  s3); t0_0 = /* x */  (0 >>>  4 &  f[s3 +: 4]) >=  (b &  b ||  ~ 8); case (c[1:0]) default: begin t0_0[29:29] =  (e[d[2:0] +: 3] ? a | 	8 : /* x */  s3 >=  s3) &&  ~| e ~^  +
c; t0_0 ^= f ? k // y + z
  :  t0_0; end -2: begin t0_0[26:1] =  k; end -3: begin begin t0_0[30:6] =  a >>>  3; t0_0 += ~ {a} +  b; end end 2'd1: begin t0_0 =  f; t0_0 &= f; end endcase casex (s3) 7: begin casex (c[1:0]) 3'd2, 2: begin t0_0 =  5'b1010 >>  (h ? d :  s3) ^~  c; t0_0 =  $unsigned(k); end 2'bxx: begin t0_0 += 3'b100 <  g <   {s3[2:1], e, d} ? byte'(k <<<  d) : /* x */  d /  16 /   2; t0_0 =  $unsigned(k  !=  b) !=  e; end 2'bx0: begin t0_0 += d[5:4] <=  16'sh9121 >>> 7 >>  4; end 2'b11: begin t0_0[c[1:0] +: 2] = /* x */  s3; end default: begin begin if (b /  16 <  e >>  9) begin t0_0 =  d ^  (t0_0[28:18] % 	7 ^  (h ~^  b)); t0_0 &= 9; end end end endcase t0_0 = (t0_0 &  t0_0 ^~  g) >  (a ~^  k <= a); end 3'b?1?: begin t0_0 |= s3[2]; case (s3) 5: begin t0_0 =  - (b  ||  'h5 *  // y + z
  f[10:9]); end default: begin t0_0 &= (e !=  t0_0 ? b :  k) |  ~ h[d[4:0]]; begin if (k /  7) begin t0_0 <<<= f; t0_0[27:4] =  - ('h65c4060a -  (h
? s3
:  t0_0)); end else begin t0_0 =  t5'(a) ===  k  &&  $unsigned($unsigned(h)); end end end endcase end 3'b1x?: begin t0_0 += ~^ // y + z
  f >= s3; t0_0 =  |
($unsigned(s3) &&  ~&	h[g[4:0]]); end 3'bxx1: begin t0_0 =  33'd3791002890; end default ; endcase t0_0[29:27] =  s3; q0 <= | e ; end
  logic signed [15:0] r1 = 0;
  always @(posedge clk) begin begin casez ({a, b}) default ; 0: begin casex ({a, b}) 2'b?1: begin r1 <=
       c +  // y + z
  (s3 <<<  2); r1 <=  ! (f ===  // y + z
  (s3 |  a)); end endcase end 2'b0?: begin begin if (5'b10) begin r1 <= // y + z
   h; end else begin r1 <= // y + z
   {g}; r1[c[1:0] +: 4] <=  (~ c |  s3
<<<  6) !=  ~|(~^ k); end end r1 <=  k; end endcase begin casex (d[7:5]) 3'b?0x: begin r1[10:0] <=  $signed(e); end 3'd4: begin r1 <=  {k, a, s3}; r1[4:4] <=  (h[31:31]  ~^  (s3 ^~  b)) !=  b >>>  h; end endcase casex (c) -3: begin r1 <=  b
+  e ? g[0:0] &&  e[7] :  b; r1[15:9] <=  (e[4:4] /* x */ ==  {h[15]}) <  d; end default: begin r1[d[1:0] +: 3] <=  k[33] ~^  ~^ e[d[2:0] +: 3]; end endcase r1 <=
 ~& (b ~^  f); end end q1 <= r1 ^ d; end
  logic [2:0] r2;
  always @(posedge clk) begin r2 <=	 (r1 >  c <=  f) >>  (f >  // y + z
  k ? 4'd13 :  k); q2 <= r2 ; end
  logic signed [0:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 15; else begin if ((r1 >>  6) -  $unsigned(^ PN)) begin begin if (d[4]	? h /* x */ :  r1 -  (r2[0] ~^  b)) begin begin if ({s3, PU, r1}) begin r3 <=  ^ d; end end end else begin begin if ({f, PU, s3[2]} ^  b) begin r3 <=  ~ r2[2:1] ? b :  e <<  0; r3 <=  {4{d}}; end else begin r3 <=  | // y + z
  (k ? d :  b  &  s3); end end begin if (d[c +: 4]) begin r3 <=	 c; end else begin r3 <=   $signed($signed(r1[13:2])); end end end end end end
  always @(posedge clk) q3 <= r3;
endmodule
