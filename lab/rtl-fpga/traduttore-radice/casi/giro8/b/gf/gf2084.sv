module gf2084_c0 #(parameter N = 1, parameter signed [5:0] K = 16) (input clk, input signed [3:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = K + y;
endmodule
module gf2084(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [18:0] q0, output reg signed [0:0] q1, output reg signed [12:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [15:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf2084_c0 u0 (clk, a ^~  ($signed(g) ||  // y + z
  b), PN, z0, v0);
  reg signed [69:0] r1 = 1;
  always @(posedge clk) begin r1[d[1:0] +: 3] <=  b; q1 <= r1 + 1; end
  logic signed [32:0] r2;
  always @(posedge clk) begin begin casex (s3) -1: begin begin r2 <=   (g === 	b) %  5'd9; r2[29:25] <=  unsigned'(h[31:7]); r2[24:9] <=  c[2:1] >>  14; end begin if (c >  11
      *  (c ? k[d[2:0] +: 4] :  a)) begin r2 <=  a /  4'sd5 <  (f /* x */ ===   h) // y + z
  ||  $unsigned(k) <<<  k; r2[23:8] <= // y + z
   & c >>  /* x */ 6; end end end endcase end q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic logic signed [32:0] t3_0 = r1[s3 +: 4] <=  r2[30:25]	>=  r2? b >>>  1 :  {4{r2}}; automatic logic [2:0] t3_1 = r2 ? e >>>  /* x */ r1 :  r2; casez (c) 4: begin begin if (b) begin begin if (('hef ^~   $signed(2'sh0)) === 	b) begin t3_1 =  ~& g &  8'd123 &&  h	!=  (k[a +: 4] ? s3 :  a); t3_1 |= h; end else begin t3_1 = // y + z
   f%  2 <=  (d[5:5] >>  t3_0) // y + z
  /  1; t3_0 >>= e ^  1'sh0; end end casez (e[1:0] + 1) 1: begin t3_1 =  & (t3_0[16:6] // y + z
  <  d); end 1: begin t3_1[0:0] <<= b; end default ; endcase end end t3_0 =  $unsigned(t3_0) ===  (g <=  r1[d[2:0] +: 3] !=  (h // y + z
  ? b :  g)); end default ; endcase t3_1 =  $unsigned($unsigned(r2)); q3 <= r1 <   f !=  g ; end
endmodule
