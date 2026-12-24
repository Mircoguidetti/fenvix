module gf2059(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg signed [32:0] q1, output [32:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [3:0] r0;
  always @(posedge clk) begin r0 <=  d[7:7]; q0 <= r0 + 1; end
  always @(posedge clk) begin : b1 automatic logic [31:0] t1_0 = g; automatic logic [47:0] t1_1 = signed'(e) ^~  b <  d; case (d[7:5]) -3: begin t1_1 >>= f +  b
      ? d[7:4] ? e[3] /* x */ ^~ 	s3
:  b :  f <=  $unsigned(4'sh1); begin if (b >  (a &  c[c[1:0]])) begin t1_0[17] =  b >>  (12 <<  5); t1_0[31:24] =  r0[1] /  1 &  a >  h; end else begin t1_1 =   (PI |  s3) // y + z
  ~^  2'd0; begin if (e) begin t1_1 =  d >=  ((h &&  a) <=  (a ===  /* x */ a)); t1_0[10] =  $unsigned(h); end else begin t1_1 =  h ^  t1_0 >  k; end end end end end -1: begin t1_1 ^= k >  b <<<  c; end 4'd6, 0: begin casex (d[7:5]) default: begin begin if ({f, 11'(h[g[4:0]] ^  // y + z
  e)}) begin t1_0[d[1:0] +: 4] =  +(~ a); t1_1[44:41] =  ~^ a; end else begin t1_1 =  {t1_1[a +: 1]} %  1; end end end 3'b00x: begin begin if (s3) begin t1_1 =  (h[12:0]	^  f <<  h) >>>  5; t1_1[28] =  (c <<  5 ? h :  t1_0) ^  $unsigned(9'sh8b); end else begin t1_0[d[1:0] +: 1] =  d &&  & d; end end case ({a, b}) 7: begin t1_0[31:30] >>= e; end endcase end -2: begin begin if (~|	(- c)) begin t1_0 >>= g ===  (4'sh2 ~^  k); end end t1_0 =  a +  ((PU // y + z
  &&  e) ^  h); end 3'bx?x: begin t1_0 =  (0 ? d[s3 +: 2] :  b) >>>  2 &&  t1_1[d[2:0] +: 4]; end 3'bx00: begin t1_0[28] =  (5'b11100 &&  b) << 
      c; end endcase begin if (d) begin begin if (b ^~  d) begin t1_0 =	 $unsigned(c /  5); end else begin t1_1 =  b ? d[6:0] ? k[c +: 2]:  {5'(h), r0, t1_0[27:26]} :  k; t1_0 =  ~	(c ==  (r0 ^  e)); end end end end end 4'd10, 1: begin t1_0 <<<= a >=  & a; t1_0 =  g ? h[0] :   1'b0 /* x */ ||  h; end default: begin begin if ((t1_0 ^~  a) /* x */ <<<  3 ? s3 :  k &   r0 |  k[s3 +: 1]) begin begin if (9'(d) -  (g ? s3 :  a)) begin t1_0 =  {7'(d ? k :  d)}; t1_0[c[1:0] +: 3] =  t1_0; end end end else begin t1_1 =  ~^ (t1_0 ? t1_1 :  g) <=  (e[d[7:5]] |  15); end end t1_0 ^= a; end endcase t1_1 *= c[3:2] %  3'sd2; begin if (4'(b)) begin case (e[1:0] + 1) 1: begin begin if (d[5] -  (g ===  k
      -  d[7:7])) begin t1_1 =  b ? 15 <<<  0 :  c[c[1:0]] <<  6; t1_0 = // y + z
   (a	>>  0) -  (r0 << 
2) ? h ^~  b :  h[d[4:0]] <<<  0 &  a; end end begin t1_1[44:29] <<<= g /  2 ||  k[30:3] ||   a <=  a |  g; t1_1 =  f; t1_0[24:16] =  ($unsigned(g) ||  t1_0 // y + z
  -   b) // y + z
  ^~   5'd3; end end 1: begin begin t1_1 =  ~^ $signed(r0) ^~  ~& (c <=  h); t1_1 <<<= {3{f[d[2:0] +: 4]}} !=  f ? a /  3  :  e; t1_0 =  (4'd12 ==  d // y + z
  %  2) >=  // y + z
  12; end end 3: begin begin if (h) begin t1_0 =  a; t1_0[1] <<<= ~& (~& g/  8); end else begin t1_1 >>= (h
      ^~  g <<  2) +  g; end end end 3: begin begin t1_0 =  1'b1 ||  15; t1_0 =  - k[30:13] |  e; t1_1[37] *= {PU, c}; end begin if (k %  7> 
+
t1_1) begin t1_0 =  b + 
      9'sh163 // y + z
  ~^  t1_1; t1_0 =  ~^ (d
<=  a); end else begin t1_1 =  ~| c; t1_0 >>= e[c[2:0]] /* x */ ? k *  (e  ? t1_1 :	 e) :   r0; end end end default: begin begin if (byte'(b *  r0)) begin t1_0 =  f[10] ? ^ r0 ||  ! g[s3 +: 2] :   ~^ t1_1 <  (h >=  k[39:19]); t1_1[47:47] =   9'd5 /  5'd9; end else begin t1_0 =  signed'({1'(k), a} &  t1_1); end end end endcase end end t1_0[31:19] -= (h[d[2:0] +: 3] ? a :  a) ? (a ==  k) -  b :  & // y + z
  (~& 12); q1 <= 33'b11010001011110110100111011010 /  3 &  + 4'd4 ; end
  wire [7:0] w2 = (s3[0:0] >>  c)  +  f;
  assign q2 = (d ===  b)	>>   k ? $signed(1'd0 ~^  e) :
 h ? d /* x */ :  f >=  32'sh5fd0178f;
  reg signed [0:0] r3 = 1;
  always @(posedge clk) begin r3 <=  g <<  6; q3 <= r3 ^ d; end
endmodule
