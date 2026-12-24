module gf1040(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [0:0] q1, output reg [12:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input signed [2:0] y); reg signed [4:0] t; t = e <<<  7; begin if (x[6:2] <<<  y // y + z
  ? s3 :  k[26:20]) begin casez ({a, b}) default: begin begin if (b < e /* x */ -  (g <  t)) begin t = $signed(g >>  0); t =  f >  e; end else begin t |= | (~& 5'sh19)	>  8'sh2e; t =  x /  /* x */ 5; end end end 2'b1?: begin t[4:4] =	 e /  4'sd5 *  b ? (b ^~  f) <<<  4 :  c * 
(f -  s3); end 2'b?0: begin begin if ((s3 <<  5 ||  y[2:0]) +  unsigned'(int'(g))) begin t[2:0] >>= h[26:26]; end else begin t[1:0] =	 t +  s3 // y + z
  <<  9; end end end endcase casex (c[1:0]) 2'b?x: begin casez ({a, b}) 3'd0, 1: begin t = /* x */  $signed(3); end 2'b10: begin t =  {x}; end endcase casex (e[1:0] + 1)  3: begin t =  19; t =  s3 <  (a ===  e ? h /* x */ :  d |  s3); end 1: begin t =  e; end 2: begin t += {5'(k), b, b}; end endcase end 3'd6, 1: begin t =  8'sh46; t &= g; end -1: begin t =  9'(d) /  1; t[4:3] <<<= t %  2 ^  h[g[4:0]]; end default ; endcase end end begin if (f[11:8] ? 32'b11110100010000100100001101111 :  2'sh2 &  b) begin t =
 15 ||  - c; begin t =  e -  h >>>  6 ||  h[25:19]	*  (g ~^  a); end end end if ({2'($signed(c[3:3]) &  c[3])}) return a; return t; endfunction
  function automatic [3:0] f1(input [7:0] x, input [7:0] y); reg signed [8:0] t; t = 7 ? b >>  4 ? h
:  s3
:  $unsigned(b); t[d[1:0] +: 1] =  $signed(y); if ({12'(b ==  a), s3, 4'(& s3)}) return s3; return t; endfunction
  reg signed [3:0] m0 [0:7]; always @(posedge clk) begin m0[s3][1:0] <= (s3^~ a ? c :  s3[2:1] ^  e) >=  (4'd4 === 
e); q0 <= m0[s3] + e; end
  always @(posedge clk) begin : b1 automatic logic signed [31:0] t1_0 = ^ /* x */ byte'(b) ? e ~^  7 :  c; t1_0[d[1:0] +: 2] =  h[d[2:0] +: 2] >=  (e[7:6] &&  g); t1_0[29:28] =  ~| (d<<  0) ? a ? k :  18	:  f	~^  1'b0; case (d[7:5]) 3: begin begin if (((2'd3 ? f :  f[s3 +: 2]) ||  f) <  b -  t1_0) begin t1_0 -= (h[14] !=  g[c]) <=  (d ? g[5] :  c) <=  (k |  d[7:5]); begin if (~&  (f[11:11] |  e)) begin t1_0[18:5] =  4'(t1_0[30:27]
-  g -  e); end else begin t1_0 =  s3 <<<  3; end end end end begin t1_0[10:10] =  ~ s3; end end 3'd5: begin casez (c) 4'b111?: begin begin if (^ (h ^~  t1_0[a +: 2])) begin t1_0[29:28] <<= e >>>  /* x */ 6; end else begin t1_0 =  (s3 ? h[21] ? s3 :  c[c[1:0]]:  c ? d :  e[3:3]) &&  '1; end end end 4'b00?0: begin t1_0 =  d[s3 +: 1]; end default: begin begin t1_0 =  ~| c & 
      g[14:14] || 
h /  16; end t1_0 += ~|t1_0; end endcase end -3: begin begin casex (d[7:5]) 3'b1x?: begin t1_0[8] <<<= b
      <<<  k; end 3'b?11: begin t1_0 >>>= b <<  7; t1_0 =  f  ? 0 :  $unsigned(t1_0 >>>  1); end endcase begin t1_0[4:0] <<<= (b ^~  b) >>>  4 <=  t1_0; t1_0[22:19] =  (t1_0[c +: 3] >>>  4 ===   ~& g) <  (d[c[2:0]] ^  12); t1_0 =  ~ (f	>  20 <=  h /  1); end end t1_0[d[1:0] +: 2] = // y + z
   b ? | (| 33'sh16f684fb0) :  8'b11101001 <=  a ||  h; end default: begin begin begin if ((int'(b) // y + z
  ||  $unsigned(f)) >>>  8) begin t1_0 =  {10'(g[c +: 1] * 	f), s3}; end else begin t1_0[c[1:0] +: 3] =  {b}; t1_0[29] = /* x */  c[2]; end end t1_0 =  f; begin if (~| t1_0) begin t1_0[d[1:0] +: 1] ^= $unsigned(d); end else begin t1_0[30:26] <<= {PS}; end end end t1_0 =  e[7:7] >>   t1_0 ^   a <=  | 4'd7; end endcase t1_0 |= + (e[c[2:0]] <=  (b |  a)); q1 <= e ? ~ (e /* x */ %  2) :  4'd11 ; end
  logic [6:0] w2; always @(*) begin w2 = | // y + z
  4 >=  f; w2[3] =  $signed((d[6:3] ||  g[14]) %  8); w2 = // y + z
   (a ||  b >>>  e)<=  (~^ h &  c); end
  always @(posedge clk) q2 <= w2;
  always @(negedge clk) q3 <= $signed(b) +  a;
endmodule
