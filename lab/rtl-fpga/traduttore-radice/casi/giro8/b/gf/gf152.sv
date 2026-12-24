module gf152_c0 #(parameter N = 5, parameter signed [5:0] K = -8) (input clk, input [32:0] x, input [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf152(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [23:0] q0, output reg signed [12:0] q1, output reg [31:0] q2, output reg [7:0] q3, output reg signed [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input signed [7:0] y); reg signed [4:0] t; t = (s3 ===  s3[2:2])	>  x ~^  ~ (e
>=  'h0); casex (d[7:5]) default: begin begin begin if (s3) begin t ^= y <=  b ==  (d &  d) !=  c <=  (y <  s3); end end end end 4: begin t =  t == 	c; end 3'bx10: begin t =  $unsigned(e[7:5] <<  1) /  /* x */ 8; t =	 33'sh492e200 |  ! $unsigned(s3); end -3: begin t[4:1] ^= 7 <<  g; end 3'bx11: begin begin if (| (~| s3)) begin begin if (((e ? t[2] :  2) ? g[15:9] :  h  ? f[a +: 4] /* x */ :  g) ||  g >  e |  e) begin t =  s3; end else begin t[4:1] =  ({PU, f, f} >=  (g >  g)) -  (e >=  /* x */ f[4] <<<  5); t =  (g <<<  s3 ~^  a) *  (e[s3 +: 2] ? b :   y); end end t =  ! 3; end end t[4:0] =  e[7:5] >>   b<<  (e[6:6] <=  s3 ? e ? f // y + z
  :  b :   c); end endcase t = // y + z
   $signed(h[29:4]); f0 = d; endfunction
  function automatic signed [3:0] f1(input signed [10:0] x, input [7:0] y); reg [8:0] t; t = y; begin if (+ (h *   e[s3]
      ^  b)) begin begin if ({1{t}} !=  $signed(b)) begin t =  e ===  (c[2:1] ? f :  h); end else begin t[7:7] =  t
%  3; end end end else begin t[5:4] =  4'(d[6:4]); t[5:3] =  e -  t5'(a) ===  x; end end t =  a ==  x ? b +  g :  f ^   e ^~  s3[1:1]
      /  3'sd2; f1 = (g ||  $unsigned(y)) > 
k; endfunction
  wire [15:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf152_c0 #(.K(8'd20)) u0 (.clk(clk), .x(~&((h[24:14]!=  2'b1)
      *  (b ? f[3:0] :  8'd231))), .y(7 <=  33'b10010000101000111000100101011 >  13), .v(v0), .z(z0));
  reg [7:0] r1 = 0;
  always @(posedge clk) begin begin if (a) begin r1 <=  ! s3 |  b; end else begin r1 <=  1; end end q1 <= r1 ; end
  always @(posedge clk) begin : b2 automatic logic [2:0] t2_0 = r1[4] ||  // y + z
  + d; automatic byte t2_1 = (PN /* x */ ? s3
      :  s3) >=  & g ||  (h ? b :  & h); automatic logic signed [11:0] t2_2 = (7 <<<  5) %  7+  (17 ? d :  k); begin t2_2 = // y + z
   19; t2_0 -= {PU}; end begin if (f0(h[25:0], 9) ^   h ? r1 :  f ==  ~ 5'b0) begin casex (s3) 3'b??0: begin t2_0 <<= {d, s3, 9'(g[d[2:0] +: 1])} ^~  b; end 3'b1?x: begin t2_2[10] >>>= a >=  'h7 >>>  0
<= int'(h); end 3'd2: begin begin if (! 33'b1001110100110110001100011010001 %  4'sd5) begin t2_0 =  d[6:4] *  t2_0 >  {s3[2], f, PS}; t2_1[6:5] <<<= + h[31:17] <=  f	>=  // y + z
  (a /* x */ ^  9'b10111); end end begin if (32'd3455960141) begin t2_2[8:7] -= {a, 6'(^ r1)} ? h : /* x */  & (~	d[a +: 3]); end end end 3'b1x1: begin casex (c) 4'bxx1?: begin t2_0[1:1] =  - b; t2_0[2:2] |= a /* x */ ~^  (k !=  16'd42279 ? g :  e[d[2:0] +: 2]); end 4'b?1x1: begin t2_1 -= 8'd63 ===  t2_1[6:6]; t2_0 >>= f0(8'd140 ||  {d}, t2_1); end default: begin t2_0[2:2] =  ((t2_2 ? c :	 a) || 
e) >>> 
      1; end endcase end default: begin t2_1 =  12 ==  (a ~^  a); casez (d[7:5]) 3'b110: begin t2_1[c[1:0] +: 1] =	 {8'(c), h[g[4:0]], c}; end 3'b1?1: begin t2_2 =  t2_1; t2_1 =  g; end 3'b001: begin t2_2[10:7] =  f1(t2_2[10:7]!=  b, r1 // y + z
  +  t2_2); end 3'b1?0: begin t2_0 -= t2_1; end default: begin t2_1 =  h; t2_2 =  $unsigned(f); end endcase end endcase begin begin if (a ? $unsigned(e) /* x */ :  e) begin t2_2 =  t2_2; end else begin t2_0[2:2] += e /  8; t2_0[1:1] -= {PS}	>>  9; end end end end else begin begin if ((f &  h[25:9]) <<<  7) begin t2_1 <<= 9'shc /  3'sd2; end else begin begin if (signed'(~^ (s3 ^~  2'b0))) begin t2_2 = ({b} ||  h) | (s3[2:0] <<<  9) +  f %  16; end end end end end end q2 <= 32'd3899395587%  1 +  f ; end
  bit signed [9:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 51; else case (c[1:0]) 7: begin case (s3) 3'd1: begin begin r3 <=  - (e ? b :
 k[38:27]) ==  ~^ {PU, PU, 5'(s3[2:2])}; r3[c[1:0] +: 2] <=  h[10] +  (f ||  b) >=  g; r3 <=  9'(s3); end end 4'd9, 2: begin r3[4:1] <=  signed'(e); end 3'd6: begin casex (e[1:0] + 1) 0: begin r3 <=  h[16:16]; end 4: begin r3 <=  (r1 // y + z
  &&  c[3:1]) // y + z
  >=  e ? $signed(g)/  4'sd5 /* x */ :  e &&  c >  e; r3 <=  b  <=  (32'b1110001111010101011010101000110
      < 
c); end default: begin r3[8:4] <=  ~^  $signed(b); r3 <=  $unsigned(f ==  c); end endcase end default: begin begin r3[9:8] <= a |  32'b10000101110011010000101111000 ? s3	*  a == 	f :  r1; r3[9:9] <=  k >>>  7 ? (s3 ? h /* x */ :  33'd8332115700) ^~  {c, 6'(r1[6:4]), 12'(c)}
      :  b; end begin r3[0] <=  f || 	a<  e; end end endcase end 2'd2: begin begin if (! r1) begin case (c) 5'd18, 0: begin r3 <=  b; r3 <=   r1 /* x */ +  b; end 4: begin r3 <=  ~& (f /* x */ <  g[15:3] *  // y + z
  e); end 5'd22, 0: begin r3 <=  32'b110011111000001110101011001001 +  (r1 ^~  s3) <=  (4'b1100 &&  s3[0]); end default: begin r3[4:1] <=  f; end endcase end end end 0: begin r3 <=  b <  e; end default: begin begin if (c / 
16) begin begin if ((PU |  a) <=  PU) begin r3[5:4] <=  f[s3 +: 4]; r3[9:7] <=  e <=  s3; end else begin r3[9:9] <=  (s3[1:1] !=  /* x */ (s3[2:1] ===  /* x */ r1[c[2:0]]))	%  1; r3 <=  g[d[3:0]] <  /* x */ $unsigned(f)
^~  r1; end end end end end endcase
  always @(posedge clk) q3 <= r3;
  reg [3:0] m4 [0:7]; always @(posedge clk) begin begin if (a) m4[g[10:8]][1:0] <= a -  b; if (b) m4[g[10:8]][3:2] <= g[c]; end q4 <= m4[s3] >>> 1; end
endmodule
