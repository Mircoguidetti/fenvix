module gf1192(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [32:0] q0, output reg signed [63:0] q1, output reg signed [31:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [35:0] w0 = f >>>  $unsigned(e);
  assign q0 = (h
~^  s3) <<<  1;
  reg signed [2:0] w1; always_comb begin w1 = 17
      >>>  2; w1 =  g; begin if (^ /* x */ (e[5:5] !=  a) <  ((s3||  w1) ^  & g)) begin w1 =   k <=  (g[15:14] ? g[11:7] :  b) ^  ((k[32:10]|  w1) ^  w1); end end end
  always @(posedge clk) q1 <= w1;
  reg [11:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1; else r2 <=  9'(g <  0);
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = r2; automatic logic [3:0] t3_1 = a <<  1 >>>  3 < w0[c +: 3]; t3_1[1:0] += (t3_1 /  5 &&  'h0)
      >  ((e[s3 +: 1] ? PN :
       w0) ^~  PI); begin if ({k} %  16) begin begin if ({b, e[c[2:0]]}) begin begin if (f[s3 +: 4] /* x */ <  t3_0 /* x */ -  PU) begin t3_1 =  {PS, w0[c +: 1]}; t3_1 =  (a ? t3_0 :  t3_0)
      >=  k ? 8'b11111111 :  t3_0[d[2:0] +: 4]; end else begin t3_0[5:3] =  ~^t3_1 |  $unsigned(3) <<< 	6; t3_0 &= 9'sh1a6 <  {k, t3_1, g}; end end end end end else begin t3_0[c[1:0] +: 4] &= unsigned'(w1) ==  w1; begin if (a ? b :  $unsigned(t3_0[7:6])) begin begin t3_1[0] ^= e ^~  t3_0 *  (a <  e[d[2:0] +: 2]); t3_0[1] <<= $signed(r2) /* x */ >>>  20'(e) !=  4'(~& 11); end t3_1[1] =  f; end else begin begin if (4'(g)) begin t3_0[2:2] =  ~& r2 ^~  ~| (| r2); t3_0 =  (t3_0 <<  7) +  20; end else begin t3_0 =  (s3 !=  f) // y + z
  <=  4'(a ? d : /* x */  c[1]); end end t3_0 += (d &  w0) >>  2; end end end end q3 <= $signed(e ===  w1) <=  k ; end
endmodule
