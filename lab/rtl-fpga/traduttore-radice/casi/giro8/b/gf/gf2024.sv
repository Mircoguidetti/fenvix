module gf2024(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [32:0] q1, output reg signed [7:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [3:0] x, input signed [7:0] y); reg [15:0] t; t = h >>  7 ? h : k[35:30] ~^  8'b10010111; case (c[1:0]) -2: begin t =
       $signed('h4 /* x */ ^ (c ? d[0] :  f[12:11])); end default: begin begin if ((d[3:0] <<<  1)
      +   e) begin casez (d[7:5]) default: begin t[12:9] =  x >>>  k; t =  ~& ((h[12:0] // y + z
  <  y) *  (3'sh0 /  5'd9)); end 3'b1?1: begin t[5:0] =  c[0]? d // y + z
  :  t[4] >>>  h; t =  19 ==  h; end 3'b111: begin t =  (g ? x :  x ? s3  :  f) >=  e; t =  f[4]; end 3'b001: begin t[5:5] *= f[10]; t =	 (x[3:0] ^  f[10:10]) ==  f[2:1] *  t !=  (a /* x */ |  c); end endcase begin if (+	x[3]) begin t =  s3
%  7 ^  /* x */ !  (t[8] | 	f); t[c[1:0] +: 1] =  c[3:2]	<<  4 ^~  {b, PS, PU}; end end end else begin t[11] =  y[d[2:0] +: 4] ^  b >>  7  ? ~^ e >  t[15:14] :  g[6:4]; end end begin if (18 ^~  y) begin begin t[6] =  h; t =  (b ? |
18 :  b) |  c[1] !=  $signed(c[3:3]); t >>>= (f >> 
0 |  e) <<< 	3; end begin t[6] =  14 <=  {4{t}}; t[13:8] =  $signed(h[d[2:0] +: 1]) ==  + t[2:0]
      ||  c <  b * 
      PS; t = // y + z
   t[a +: 4] >=  d; end end else begin t[9] =  15; end end end endcase f0 = (e ? 10 >>>  3 :  g) ~^  ~ d[7]; endfunction
  always @(posedge clk) begin : b0 automatic logic [32:0] t0_0 = a; automatic logic [31:0] t0_1 = ~| g; t0_0 =  t0_1 <<  e; t0_0 =  PI >>> 8; casez ({a, b}) default: begin t0_0[d[1:0] +: 1] =  e[s3 +: 3] ^  (d[6:5] ^~  /* x */ 'h2113e3c4); end 2'b??: begin begin if (t0_0[a +: 3] <=  (f ^  a) ===  ~& (5'd10  >  t0_0)) begin t0_1 =  ~& f ^~  // y + z
  t0_1[0] ? f :
       k[c +: 4]
||  5'b1010  ? s3[2:2] : b ? t0_0[c +: 2] :  e[2]; begin if ({t0_0}
<<< 	$unsigned(t0_0)) begin t0_0[31:29] =  t0_1[21:9]
>>>  4; end else begin t0_1[31:30] =  ~
2'sh1; t0_0 =  {PU, f[a +: 4], h}; end end end end t0_0[21] ^= 1	|  {k, k}; end endcase t0_1[11] =  {12'(~ g), e[s3]}; q0 <= a *  (d ^  f[c +: 1]) ; end
  always @(posedge clk) begin : b1 automatic logic [3:0] t1_0 = {1{PS}} &  d; t1_0[2:2] >>= $signed(h * {PU, e}); t1_0 =  e /  16; t1_0 >>= | f[10:9] >=  (e >  // y + z
  PI
      &&  h -  h); t1_0 <<= e[a +: 4] >> 	2; q1 <= ! (b !=  d) %  8 ; end
  logic signed [32:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 17; else r2 <=  | // y + z
  f;
  always @(posedge clk) q2 <= r2;
  reg signed [31:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[s3][15:0] <= {h[31:22], PS, 1'(c[c[1:0]])}; if (b) m3[s3][31:16] <= f0(r2[17:14], 0
>=  r2); end q3 <= m3[h[2:0]] >>> 1; end
endmodule
