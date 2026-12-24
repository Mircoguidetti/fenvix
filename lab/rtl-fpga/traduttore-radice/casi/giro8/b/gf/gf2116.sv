module gf2116(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [12:0] q1, output reg [63:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [32:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else begin if (b /* x */ / 
3 /  4'sd5 <<<  5) begin begin if (|  h  *  5 && 	g) begin begin if ((h ^~  a) +  f) begin r0 <=  {e[3:3]} %  2 <  | (c <  /* x */ d); end else begin r0[18:11] <=  (a ? $signed(d[6]) :  19 &  f) /  3; r0[11] <= 'h76023dae <  h; end end end end casex (s3) 3'b1x0: begin begin if (b ? ! s3 ==  k :  {PS}) begin r0 <=  s3 *  (8'sh66 - 
      c ~^  19); end else begin r0[d[1:0] +: 1] <=  h; end end begin if (f %  1 >>>  3) begin r0 <=  - (f[7:1] |  /* x */ 16'sh950f); end end end endcase end end
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic logic [7:0] t1_0 = (e[d[7:5]] ? f[4:4] :  e) &  (r0 >>  s3 ^~  g %  4'sd5); automatic logic [7:0] t1_1 = (f >  e[3:2]) /  5'd9; automatic logic signed [11:0] t1_2 = d >=  a; begin if (5'sh15 - 
t1_1) begin t1_2 >>= {r0[21:18], b, 7'(33'b1011011101101000101111100110010)}; end else begin t1_0 =  (e >=  d[a +: 2]) >>  4; begin if (a) begin t1_2[11:11] |= {k}; end end end end t1_0[7:7] -= ~& (c <<<  b) <=  (g ~^  g <= g); q1 <= e ; end
  reg [15:0] m2 [0:7]; always @(posedge clk) begin m2[s3] <= PN; q2 <= m2[h[2:0]] >>> 1; end
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = 32'sh820d565f^~  b ^  h	+  s3
<  20'(k); begin if ({PS}) begin t3_0[c[1:0] +: 3] &= a <   (16'd28587 ||  3'b100 /  2); end end t3_0 =
       s3; t3_0 =  k; q3 <= + // y + z
  (c >=  a) ; end
endmodule
