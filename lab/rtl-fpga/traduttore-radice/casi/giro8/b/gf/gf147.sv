module gf147(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output signed [0:0] q1, output reg signed [63:0] q2, output reg [32:0] q3, output reg signed [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input [2:0] y); reg signed [15:0] t; t = e  <  c; t =  {e}; if ({11'(| e), 9'(d <=  e[5])} ? t[15:5] :  $unsigned(x) +  unsigned'(y)) return 4'sh4; return t; endfunction
  always @(posedge clk) begin : b0 automatic int unsigned t0_0 = h[s3 +: 1] ? b :	 a ~^  e; casex (c) 5'd10, 3: begin t0_0[28:28] &= $signed({a, PU} &&  ~| t0_0[d[4:0]]); t0_0 *= e << 	(c
< 	h[d[4:0]]); end 4'b0x?0: begin begin if (k - ! g[c] ^~  // y + z
  ^ h) begin t0_0[31:30] =  (c[3:2] ? g[8]:  k[39:39]) /  5 <<<  7; end else begin t0_0 =  c >>  4'(a); end end t0_0[6] = // y + z
   k; end 4'b0001: begin t0_0 = /* x */  ^ f <<< 
      8; end 4'b10x1: begin begin t0_0[20:12] =  t0_0 <=  (d	? b :  f) ^~  h; t0_0[20:19] =  'h7 /  8 ==  (e ^~  9'sh188 // y + z
  ? f	:  b); t0_0[29:28] =  ~| (! f); end end default: begin begin if (f) begin t0_0 >>= ~| 0; t0_0[18] =  d[2:1]
      &  20'(b); end end end endcase begin if (f[12:12]) begin t0_0[14] =  {2{6'({2{9'(s3[0:0])}} ? 'h5 :  d >>>  /* x */ 1)}}; begin if (g -  (d ? b ^~  e :  s3 +  3)) begin case (e[1:0] + 1) 4: begin t0_0 =  (h != 
      s3) >>  1; end endcase t0_0[c[1:0] +: 2] = e &  (33'd550457604 // y + z
  >=  // y + z
  d ? e[5] :  s3[2:1] <<  6); end else begin t0_0 =  d << 9; casez ({a, b}) 2'b00: begin t0_0 += (b |  e) <<  (b ^~  s3) ? (f ? e :  d) // y + z
  ^~  | b :  f; end 2'b??: begin t0_0 =  (g ? c[2:0] :  g ^~  'h7efdcf56) >  /* x */ k[28:8]; end 2'd1: begin t0_0[16:9] ^= (g ==  c) >=  (b <  b? {2{PS}} :
 f); end 2'b10: begin t0_0 -= $signed('h2 ? d[6:2] :  $signed(h)); end default: begin t0_0 =  s3 &  b || 
33'b11110010110110000111011001111110 ^ 
      (c ~^  s3); t0_0 -= f
/  3'sd2; end endcase end end end end begin if (g ? byte'(c
      ? h
      :  b) :  {g, c}) begin t0_0 = /* x */  {1{8'(t0_0[g[4:0]])}}; t0_0 =  'h1 %  16 >>  b > 
      f %  2; end end q0 <= {PU, 12'(unsigned'(h)), 12'($signed(s3))} ; end
  wire signed [7:0] w1 = e[d[7:5]];
  assign q1 = g;
  reg [7:0] m2 [0:7]; always @(posedge clk) begin m2[c[2:0]][3:0] <= (s3 ? 8'b111 // y + z
  : /* x */  f[s3 +: 2]) <<<  // y + z
  (f0(a, b) <=  a); q2 <= m2[h[2:0]] ; end
  reg [47:0] r3 = 1;
  always @(posedge clk) begin begin if (a <<<  3 <<<  16'sh57aa) begin r3[25:21] <=  c; r3 <=  k <<  0 <=  $unsigned(1'sh0); end else begin begin if (d[6:6]) begin begin if (g[8:4]) begin r3 <=  'h6 *  f; end else begin r3 <=  c ==  ^ g ? $unsigned(e)? w1 &  w1 :  20'(k) :  (c ~^  w1) /  4'sd5; end end end else begin begin if ($unsigned(d) >=  b) begin r3 <=  (a ? 3'd4 >>>  3 :  c ~^  b) /  16; end else begin r3 <=  c; end end end end r3 <=  a!=  k[34] ~^ 	{PS, 12'(7)} <  (k ? f
:  e); end end q3 <= r3 ^ d; end
  logic [2:0] w4; always_comb begin w4 = ~| (w1[5:5] /* x */ >>  f[11:9] ? c <=  r3  :  s3 ||  w1[7:7]); w4[1] =  c <<  2; end
  always @(posedge clk) q4 <= w4;
endmodule
