module gf2101(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg [32:0] q1, output reg [32:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  bit [5:0] r0;
  always @(posedge clk) begin r0 <=  {b, c}; q0 <= r0 + 1; end
  always @(posedge clk) begin : b1 automatic logic [30:0] t1_0 = s3 <<  $signed(b); automatic t5 t1_1 = + r0 ==  (+ a ===  b); automatic logic signed [6:0] t1_2 = f /  // y + z
  16; t1_0[20] =  (f /  4 ? b *  s3 :  s3) <<<  ~^ a; begin if (g) begin begin if ({b, PU}) begin case (s3) -3: begin t1_1[1] =   (k
? ~^ h :  ~& f[9]) ? {h[4:2], PU, f} :  6; t1_1[2:1] += r0[2:0]; end 4'd12, 3: begin t1_2 <<<= b ===  (c ? h ^~  t1_0 :  b >>>  3); t1_2 >>>= (5'd5 ~^  c)	===  d
      / 
      5 ? e :  k[24:15]; end default: begin t1_0 =  r0[3]; t1_2 =  $signed((c <<  0)+  h); end endcase end else begin begin if (k[10:3] ||  b) begin t1_0[d[1:0] +: 4] >>= (r0 ? 'h6e
*  b :  f) - 	(b |  f
      &  g[a +: 2]); t1_2[2] =  33'sh1ee6de8cd
      ^~  (r0	~^  d[4:4]) <  s3 >>  7; end else begin t1_1[2:1] =  t1_1 >=  1'sh0 |  k |  4'd2; t1_0[14:11] -= {t1_1, 5'({g, 12'(k // y + z
  *  s3)})}; end end t1_2 >>>= 20'(c) >  ('h2e ~^  b) +  /* x */ (c >>>  8); end end t1_0 =  d; end end q1 <= $unsigned(d) ^  a ; end
  always @(negedge clk) q2 <= 8'd129 >>  7;
  reg signed [31:0] m3 [0:7]; always @(posedge clk) begin if (k[d[2:0] +: 2] *  e ===  k ? k -  r0 <<  7 :  s3) m3[g[10:8]] <= c /* x */ &&   f ||  ~ e; q3 <= m3[h[2:0]] ; end
endmodule
