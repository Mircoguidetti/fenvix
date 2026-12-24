module gf1028_c1 #(parameter N = 1, parameter signed [5:0] K = 14) (input clk, input [32:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = x % 5;
endmodule
module gf1028(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [32:0] q0, output [11:0] q1, output reg [12:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] w0 = {a}  |  k[d[2:0] +: 4] <=  $signed(a);
  assign q0 = 3'sh1 ||  /* x */ g[12:11];
  wire [3:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1028_c1 #(.K(19)) u1 (.clk(clk), .x($unsigned(d[6:4] /  4
      |  d)), .y((s3 /* x */ ||  g) /* x */ ^~  (20 ^  a) >>  5), .v(v1), .z(z1));
  int unsigned r2 = 1;
  always @(posedge clk) begin begin begin begin if (w0) begin r2 <=
 1'd0; r2[20:17] <=  d; end else begin r2[29:28] <=  ! // y + z
  e - (b >>>  (g >>>  d)); r2 <=  (g & 
h[d[4:0]] <=  g) !=  PU %  3'sd2; end end begin r2 <=  (e[s3 +: 2] ||  a) ===  d |  d; end end r2[29:29] <=  ~ a >=  h; end q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic shortint t3_0 = g[14:14] ~^  a ^  k[33]	? a :  3'd2; automatic logic [7:0] t3_1 = $signed(5 !=  r2 ||  b !=  e); automatic logic signed [47:0] t3_2 = (s3 ^~   c) +  (1'd0 /* x */ -  (s3 ? a : /* x */  g)); casex (c[1:0]) 6: begin case ({a, b}) 0: begin t3_1 += t3_0[a +: 1]
+  r2 /* x */ %  4; begin if (g) begin t3_2 =  h[27:26]; end else begin t3_0 =  k[36:35]
+  (s3 ==  d) ===  (t3_1 ~^  t3_0 ? g -  t3_2 :  c); t3_2 =	 {f}; end end end 3'd2, 1: begin t3_1[6:6] =  a; end 3'd4, 2: begin begin if (t3_1) begin t3_2[c[1:0] +: 2] =  g; end else begin t3_1[6] =	 t3_2[d[2:0] +: 3]; end end begin if (|h -  (g |  $signed(b))) begin t3_1 += ~ ((c ? c
      :  c) <  (8 ^~  r2)); t3_1 =  w0 * 
t3_1; end else begin t3_0 =  - // y + z
  t3_0[11:4]; t3_0[1] =  g; end end end endcase end default: begin t3_1 =	 {b, 5'(r2 >=  t3_2[s3 +: 4])}; end endcase t3_2 <<= (g[10:5] ? s3 :  f ? 13 :  r2) /* x */ ===  (t3_0 <<  r2[a +: 2] ? {PS, w0} :
       k[30]); q3 <= ~& d[3:3] ? ('h4504a9dd ~^  h[12:5]) >=  ^ b  :  signed'(t3_1)	<<  0 ; end
endmodule
