module gf154_c2 #(parameter N = 8, parameter signed [5:0] K = -4) (input clk, input [3:0] x, input [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = ~y;
endmodule
module gf154(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [31:0] q1, output [18:0] q2, output reg signed [7:0] q3, output reg [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [11:0] r0 = 1;
  always @(posedge clk) begin r0 <=  (a
<  e[5:5]) *  b ? ~ h >>>  2 :  e[s3]; q0 <= r0 ; end
  logic [69:0] r1 = 1;
  always @(posedge clk) begin casez (d[7:5]) 3'b100: begin r1 <=  {b}; begin if (d ? b &&  h[7:0]  :  $signed(g <<  g[d[3:0]])) begin begin if ({k, 4'(r0), 4'(b)} >  e[6:6]  >  (c&&  c +  /* x */ r0[3:0])) begin r1 <=  a >  /* x */ $unsigned(f) || 	c; end else begin r1[d[1:0] +: 1] <=  h[22] ^~  s3; r1 <=  ($unsigned(k) ? 2'b0 :  r0) ||  b; end end begin if (h %  16) begin r1[42:22] <=  {r0, PU} >=  $signed(h); end else begin r1[32:7] <=  | (d *  (r0 |  f[9:9])); end end end else begin case (c[1:0]) 2'd2: begin r1 <=   (32'd860712223 >>>  f[a +: 3] >  8) /  3'sd2; r1 <=  b; end 2'd0: begin r1 <=  b ===  d; r1[49:36] <=	 g ? (c[1:0] &  // y + z
  k) != a :  32'd4115931578 <<<  5; end -3: begin r1[68] <=  (g ~^ 
a ^~  k[c +: 1]) *  ~^ 12; r1 <=  ~& (e ? k :  a) ^~  (r0[3:3] ? k[17:13] :  h[23]) <<<  {r0}; end 3'd6, 2: begin r1[55:24] <=  & a &  33'd6429154281 ===  r0; end endcase begin if (c /  16) begin r1[17] <=  s3 >>  // y + z
  4 >>  6; r1 <=  f; end else begin r1 <=  k[0] ^  g ? e >=  d
: d[5:5]  >=  d ~^  k; r1 <=  g *  ((g ||  f) ~^  (10 |  c)); end end end end end default ; endcase q1 <= r1 ^ d; end
  wire [15:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf154_c2 #(14) u2 (clk, 0 +  g[12:7]^~  $unsigned(r0) /  /* x */ 4, ~^	k, z2, v2);
  always @(posedge clk) begin : b3 automatic logic [69:0] t3_0 = ~| r0[3]; begin t3_0[c[1:0] +: 2] =  k[26:20] ^  (e ~^  c ||  d); t3_0[30:4] =  $signed(~| c); t3_0 |= t3_0; end begin if (h) begin case (d[7:5]) 4: begin begin if (({PU, g, t3_0[5:3]} ? k :  f) ? 18 :  k) begin t3_0[13] |= f >>>  1; end else begin t3_0[61] =  k[s3 +: 2] ? ~& k[s3 +: 2] :  e; t3_0 =  r0 <  (4 &&  r1[40:27]) <  $signed(d[7:7]); end end begin if (! (8'sh5d ? e[2] :  PI) <  r1) begin t3_0 =  ^ (r1 *  h) /  4; end end end 3'd1: begin casex (c) 4'b1?x0: begin t3_0 =  d[3:2] ? 1'sh0 :  {d}; t3_0 |= $unsigned(e) %  7; end 4'b1x?x: begin t3_0 <<= {f, h}; end 4'b?11?: begin t3_0 =  {3{8'(t3_0[43] ? a :  ~^ h)}}; t3_0[c[1:0] +: 3] =  k[8]; end endcase case (d[7:5]) 4'd2, 1: begin t3_0 =  f; end 3: begin t3_0 |= ~^ (k ^~  d[c[2:0]]) ? $unsigned(g)
      :  c; end 4'd15, 0: begin t3_0[58:51] =  e[1:0]; end 4'd3, 1: begin t3_0 =  e /  2; t3_0[42:29] =  a >>>  0; end endcase end 7: begin begin if ((33'sh7f1bdd8a &&  s3[0] >>>  g) ~^  3'sh5) begin t3_0 =  4'(b) /  16; end else begin t3_0[9] =  (k |  t3_0[53:36]) /  16 // y + z
  |  a; t3_0 =  9'(r1); end end end 4: begin t3_0 <<= g ? s3[1:1] /* x */ :   b; begin if ($unsigned(s3) ? r0 ^ 	e :
       a) begin t3_0 ^= ~^ h; end else begin t3_0 =  b; t3_0[58:38] <<<= 33'sh7b0f832a >>>  2; end end end endcase casez (c[1:0]) 2'b01: begin t3_0 =  {3{PS}} >  r1[d[2:0] +: 3]/  4; casex (s3) default: begin t3_0 =  5'd7 / 	4; t3_0[16] = /* x */  (k <=  ~^ f) <<  0; end 3'b11?: begin t3_0[14] ^= $signed(r1) >=  d ? b :  11 ? {PU} :  b; t3_0 += ! h; end 3'b110: begin t3_0 |= ! k[36:23] << 
3; end 5: begin t3_0[69:44] =  | (h != e[3:2] >>  0); t3_0[d[1:0] +: 3] =  b
      |  c; end endcase end default: begin begin t3_0[c[1:0] +: 4] >>>= ~| s3; end end endcase end else begin begin if (($signed(a) <=  $unsigned(k)) <<<  ~^ (d ~^  e)) begin t3_0 =  16 >=  t3_0[66:25]; end else begin casez (c[1:0]) 2'b11: begin t3_0[57:34] =  $unsigned(e *  (h ===  a)); end 2: begin t3_0 <<<= ~| h[d[4:0]]; end 2'b1?: begin t3_0[d[1:0] +: 1] =  'h44 <<<  'h346e65b3; t3_0 =  $signed(f) ? ~^ /* x */ {d} :  17; end 2'b1?: begin t3_0 -= 20'(k ? h :
       r1 +   e[s3 +: 3]); end default: begin t3_0[c[1:0] +: 4] =  (c ? r1 +  /* x */ g :  c <=  // y + z
  g) ||  g; t3_0[65:37] =  32'b100001010010100010011011111011 >>>  3  ~^  e; end endcase end end begin t3_0 =  c[3:2] !=  r1; t3_0 <<<= (r1[40:22] >  e) >>>  3; t3_0[19:15] >>= b; end end end q3 <= c ? a // y + z
  :  s3 >  c ; end
  reg [15:0] m4 [0:7]; always @(posedge clk) begin m4[s3] <= b ==  f[2:2]; q4 <= m4[h[2:0]] >>> 1; end
endmodule
