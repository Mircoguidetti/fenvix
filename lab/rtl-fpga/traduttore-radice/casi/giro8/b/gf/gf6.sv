module gf6_c4 #(parameter N = 7, parameter signed [5:0] K = -19) (input clk, input [32:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x - K; assign v = y >>> 1;
endmodule
module gf6(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [63:0] q1, output reg [32:0] q2, output reg [12:0] q3, output [35:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [31:0] t0_0 = $signed(a); automatic logic signed [2:0] t0_1 = int'(c /* x */ ===  g
|  h); case (e[1:0] + 1) 3: begin begin if (h[c +: 4] +  ! (a >  t0_1) <<< 
      {2{PU}}) begin begin if ((b >=  // y + z
  (b ^~  f)) -  /* x */ s3) begin t0_1 >>>= {a, c, 5'(f)}; end else begin t0_0 ^= e; t0_0[c[1:0] +: 4] =   {t0_1, k} <<<  9 ||  k ? $signed(t0_1)
      :  {8'(s3)} |  f	>  k; end end end end {t0_1, t0_0} =  f[11:2] >  k ||  t0_1; end 1: begin begin if ($unsigned((b ? b :  f[12:8] >=   t0_1) ~^  t0_1)) begin case (c) 5'd24, 2: begin t0_0 =  ^ d; t0_0 =	 t0_1; end 4'd10: begin t0_1 =  ~& byte'(s3[1:1]) <<  7; t0_0 -= a; end -3: begin t0_1[1:1] =  (e	>>> 
(h  |  f[s3 +: 2]) <  (g
%  4 ? f :  32'b1111101000001110001010000101100)) +  (s3 <  (f >=  g[10:6]) >  b +  e[d[2:0] +: 3]); t0_1 =  f >=  $signed(t0_0); end 1: begin t0_1 >>>= g[15:15] << 
d; t0_0 =  k *  ~| f[7:2]; end default ; endcase end end t0_1 =  12 ? t0_1 :   f; end default: begin begin if ({c, t0_0}) begin t0_1[1:0] =  {PU, t0_1[2:0], b}; end else begin t0_0 =  (a
      &&  h[a +: 1]) >=  a <  b ===  ^ (t0_0 <<<  1)  >>>  6; t0_0 =  - k; end end end endcase case (d[7:5]) 2: begin begin if (k) begin begin if (e[4]) begin t0_0 =
       ~^ 11&&  f; t0_1[0] = /* x */  (h[29:28] %  3 // y + z
  &&  c[1] ~^  t0_1) % 
      3; end end begin if (! c) begin t0_0 =  ({c}  >  (1'b0 ==  e[1])) %  16 +  ((b ||  k) &  (b ||  a)); end end end end end 4'd5, 3: begin begin if ($signed(9'(9'b110011011))) begin t0_0[18:6] =  $unsigned(| f); end end end endcase begin if ((b %  5 <  s3[2:2] ? t0_0 :  t0_0[6:0] ||  PU &  f[12:7]) ==  ((t0_1 &&  c)
      <  (e ==  b) |  d)) begin case ({a, b}) default: begin casez (s3) 3'b0?0: begin t0_1 =  |  s3 >=  g; end endcase end 2'd3: begin casex (c) 5'd27, 0: begin t0_1 =  1'b0 ~^   (g ===  t0_1 /* x */ >>>  5) // y + z
  /  16; t0_0[27] -= d *  b ? $unsigned(h)
:  b !=  /* x */ (5'sh4 /* x */ ^  s3) <=  c %  3; end 4'b?001: begin t0_1 =  ~& h; end default: begin t0_1 |= & (e[5:5] <=  (2'd1 ^  e) /* x */ *  k); end endcase end 2'd3: begin begin t0_0 <<<= t0_1 /  2  ? h inside {6, [4:47]} :  a; t0_1[2:2] -= ({PS} // y + z
  ||  ^ k) -  $unsigned(a /  (s3 <=  a)); t0_1 =  k[36:10]; end end 3'd1, 1: begin begin if (h inside {4, [3:73]}) begin t0_0 >>= ((a ^  t0_1)	!=  a) /  16 < 
^
      t0_1[1:1] >>> 
      9; end else begin t0_0[28:17] =  '1; t0_1 =  e ~^  g; end end t0_0[21] <<<= (g[15:15] <<  s3) /  /* x */ (g inside {8, [2:34]} ? b *  d
      :  2'd2); end endcase begin begin if (d ^~  d) begin t0_0 >>>= ~^ ((5'shb ^~  17) +  {d[1:1]}) ~^  $unsigned({4{h}}); t0_1[2:0] -= k <<<  /* x */ 7 ? e :  d; end else begin t0_1 =  $signed({t0_1, b, f} <<<  c); end end begin if (c <<< 	7) begin t0_1[2:1] ^= b <   b <<<  1; end end end end end begin if (e) begin t0_1 &= 4'b10 *  a; end end q0 <= e ; end
  reg [15:0] m1 [0:7]; always @(posedge clk) begin m1[s3] <= (b // y + z
  &  {f[7:5], 9'(e), PS}) <<   k; q1 <= m1[c[2:0]] * d; end
  reg [3:0] w2; always @(*) begin w2 = b; begin if (s3[1:1]) begin case (c) default: begin begin if ((k ||  b) ===  ~| (f -  (d[s3 +: 4] & 	e))) begin w2[3:3] >>= e %  4; end else begin w2[3:3] =  byte'(h ==  (k ||  32'd1906560611))	|  h[d[4:0]]; end end w2 <<= unsigned'(s3[1:1]); end -3: begin w2 -= w2 ==  ~^ (b ? e[7:0] :  w2) &  (f ^~  f) *  /* x */ 5; w2 =  (b ? h[23]  >>> 
      (a >=  w2[3:1]) /* x */ :  '1) |  g; end endcase end end end
  always @(posedge clk) q2 <= w2;
  reg [31:0] w3; always_comb begin w3 = h /  /* x */ 3 <<<   a; w3[21:17] =	 (s3[2:2] !=  (e
      <<   3
&&   f)) /* x */ > 	(! a/  7 <  (b <=  s3)); end
  always @(posedge clk) q3 <= w3;
  gf6_c4 #(.N(4), .K(-7)) u4 (.clk(clk), .x(8), .y(w2), .v(q4[19:0]), .z(q4[35:20]));
endmodule
