module gf1060_c2 #(parameter N = 3, parameter signed [5:0] K = 20) (input clk, input [32:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = x % 5;
endmodule
module gf1060(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [3:0] q1, output [15:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic int t0_0 = s3; automatic logic signed [69:0] t0_1 = e; automatic byte unsigned t0_2 = ~^ (~| s3); case (s3) 3: begin t0_0 += 5; end default: begin t0_1 =	 t0_2[5]; t0_2[d[1:0] +: 4] &= | d; end endcase begin if (a) begin begin if (c >=  g) begin begin if (f -  t0_0 >>> 
      4) begin t0_0 =  ~ t0_2; t0_0[31:27] |= s3[1:0]; end else begin t0_1 |= t0_1; end end t0_0 &= k <  t0_1 |  s3[2]; end else begin begin if (t0_1) begin t0_2 =  {9'(h), k}; t0_0[29:29] += s3[2:2]< 
b <=  c[3:3] &  c; end end begin if (f) begin t0_2 =  & t0_1[c +: 1]; end end end end end end q0 <= signed'(t0_1) ; end
  always @(posedge clk) begin : b1 automatic int unsigned t1_0 = unsigned'($signed(a)); casez (s3) 6: begin t1_0 =  $unsigned(t1_0); t1_0 =  (4'd12 /* x */ ? a /* x */ :  ~ 'hf4) ? h[31:5] // y + z
  :  t1_0 ||  3; end 3'b?1?: begin t1_0[24:5] += ! 3'sh7 %  7; end default: begin t1_0 =  d[7:3]; end endcase begin if (a // y + z
  ||  (c ? c :  a)) begin begin if ((s3 ^  e) +  int'(k[30:29] ||  a)) begin case ({a, b}) default: begin t1_0[4:2] =  ~| b; t1_0 =  33'd7136271255; end 3'd0, 1: begin t1_0[13:13] =  (a %  5 ? t1_0[s3 +: 1] :  g) ? k[d[2:0] +: 1] :  a
>  ~ e; end 1: begin t1_0 =  s3 ^~  f[10:10]; t1_0 >>= (f -  s3) *  (b %  3'sd2) // y + z
  !=  (a &&  e[d[7:5]] ? {1{h[d[4:0]]}} :  s3); end 4: begin t1_0 =  f <<  4 >>  8; t1_0 =  g==  g[d[3:0]] |  f[d[2:0] +: 4] ==  d	? d ==  f[d[2:0] +: 3] :  ~& c[2:1] // y + z
  ~^  (b &&  s3); end endcase t1_0[26:23] =  signed'(s3  >>>  1) >=  1'd0 * 	d; end end end end casez (d[7:5]) 1: begin t1_0[30:30] =  ((a ? h :  e[d[2:0] +: 3]) >>  0 +  e) +  $signed(33'b11010101010100000000100001010101 <<<  1); end 3'b000: begin t1_0[24:14] *= byte'((d <=  5'sh4) %  16); t1_0 >>= (k[a +: 4] >>  /* x */ {PS, g, PU}) %  4'sd5; end default ; endcase q1 <= ~| c &&  t1_0[g[4:0]] ; end
  wire [7:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1060_c2 #(.K(5)) u2 (.clk(clk), .x($unsigned('0)), .y((g[c +: 1] /  5'd9 ==  // y + z
  k[26:25])  *  ({c} >=  unsigned'(s3[0]))), .v(v2), .z(z2));
  reg [15:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[g[10:8]][7:0] <= (d |  (k[37:3] ? c :	 k)) >>>  3; if (b) m3[g[10:8]][15:8] <= b /  1; end q3 <= m3[h[2:0]] ; end
endmodule
