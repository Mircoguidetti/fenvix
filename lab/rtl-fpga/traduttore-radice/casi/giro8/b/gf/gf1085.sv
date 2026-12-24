module gf1085(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [7:0] q1, output reg [63:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [10:0] x, input [7:0] y); reg signed [15:0] t; t = f >=  (f ^  3'd7 ~^ PN >>  PN); casez ({a, b}) 3'd1, 1: begin t =  (PS -  /* x */ (t[13:9] ==  e[5:4])) %  16; t =
 (d ? h[22:20] : /* x */  x) >>  s3==  (y[7:2] ===  9'sh114); end 2'b1?: begin begin if (h ^~  s3 <  s3 ^   ^ f[a +: 1]) begin t[10:6] |= f; end else begin t =  ! ('h5 ===  e &&  g); begin if (t ? 17	:  d >>  d ^  /* x */ b) begin t[c[1:0] +: 2] =  (h |  int'(b)) == 	(k ^~  k[7:7]); t >>>= {g, k} %  8; end else begin t[15:4] <<= a >>>  int'(a) %  4; t[d[1:0] +: 4] =  'h3980dac2; end end end end end 2'b10: begin t =  '0; end -3: begin t <<= ! (s3 ? a :  9'd464)
*  t; end default: begin t[11:9] =  - (& y[c +: 3]) ||  (h ? 32'shbb0b1e34 *   y : c); t[9] =  $signed(t)  *  4'(s3); end endcase t =  e >>  2; if (PS %  3) return - x; return t; endfunction
  function automatic signed [3:0] f1(input [3:0] x, input [7:0] y); reg signed [8:0] t; t = {PS, 1'(6 /  4 ~^  h[18])}; t[1:0] =  (h &  b) /  4'sd5; begin casez (d[7:5]) 3'b?1?: begin t[7:4] =  ~| (16'shf282 /* x */ %  16); end 3'b?01: begin begin if (& g) begin t[1] =  f[5:5]; t =  (a ? x ===  b :  e) !=  ($unsigned(h) ^~  0); end end case (e[1:0] + 1) 2: begin t =  (s3 >>  3) *  y &  a; t =   a; end 4: begin t =  f[5:3]; t =  (s3 ^~   f[6:6] ||  c) *  (b <<  (y[7:3] ? x :  b)); end default: begin t =  g[10:5] ===  18; t[4:3] =  h[d[4:0]]; end endcase end 3'b010: begin case (c[1:0]) -2: begin t =  f; t |= ~& b; end default ; endcase begin if ($signed(s3 <<  1 ^~  + x)) begin t <<= t*  {PU, PS, b}; end else begin t >>>= {a, h, PU} ? 1 >  g :  x; end end end endcase begin if ((b ? t :	 e[3]) &  t[1]) begin case (e[1:0] + 1) 2: begin t =  b; t[1] =  {7'(^ h), PS, s3}; end 1: begin t[0] =  + a	!=  /* x */ t[8:5]; end default: begin t =  c||  a ||  {PS, PU}; t = /* x */  ~ (e+ 
      d); end endcase t =	 c ||  d; end else begin t[d[1:0] +: 3] = // y + z
   y
      |  $signed(9'd53); begin if (d) begin t[8:8] =  b >  e[a +: 1]; end end end end end t[c[1:0] +: 1] >>>= 8'shd0; f1 = ~ {y, b}; endfunction
  always @(posedge clk) begin : b0 automatic int t0_0 = ! (c | + c); automatic logic [0:0] t0_1 = b /* x */ >>  5; automatic logic [0:0] t0_2 = {g[c], a, b}; t0_0 =  a &  s3 * e >=  {f}; begin if (g[3] +  (k &&  t0_2)) begin t0_2 =  $unsigned(g[2:1] -  /* x */ 19); t0_1 =
 $signed(h); end else begin t0_1 =  g; end end t0_1 =  32'sh4911f41e; t0_1 = (a <<<  7 ? e !=  k :  t0_2 >>> 1) /* x */ >>  ({h, 12'(12), h} ===  e[d[7:5]]); q0 <= t0_1 +  (t0_2 &&  b) ; end
  reg signed [0:0] w1; always @* begin w1 = 9 ^  h >>  1; w1 <<<= h; w1 =  w1 ? c[3:1] :  + a; end
  always @(posedge clk) q1 <= w1;
  always @(negedge clk) q2 <= g >> 	9'd372 >  e;
  reg signed [7:0] m3 [0:7]; always @(posedge clk) begin m3[g[10:8]][3:0] <= e <=  w1 <  f1(d[6:5], k[s3 +: 4] // y + z
  <<  7); q3 <= m3[s3] >>> 1; end
endmodule
