module gf2105(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg [63:0] q1, output reg [12:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [15:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else r0[14:14] <=  (g|  s3[2:0]) %  4 >>  e;
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic shortint t1_0 = $signed(b); automatic t5 t1_1 = (~& b &&  a) <<<  // y + z
  5; t1_0 *= + /* x */ t1_0; t1_1 = {c}; t1_0[d[1:0] +: 1] =  9'(k +  f); begin if (h) begin t1_0 <<= - r0[c]; t1_0 =  g ? b :  s3 /  4 ? k :  k; end end q1 <= s3 ^~  // y + z
  t1_1 <  b *  c[3:3] ; end
  always @(posedge clk) begin : b2 automatic logic signed [32:0] t2_0 = (b /  5 ^  c) %  3'sd2; automatic logic [15:0] t2_1 = g[13] <<<  9; automatic logic signed [31:0] t2_2 = a >>>  1 ^~  a >>> 
      9 <<< 5; begin begin if (- t2_0 <  ((r0[12] ? c :  5) !=  t2_1)) begin case ({a, b}) default: begin t2_0[11:6] =  t2_0 ^  f; end 2'd3: begin t2_1 =  (9'sh98 ? d :  t2_2)	>  $signed(t2_1); t2_2[24:22] =  k[31:29] <<<  (1'sh0 ? d[4:2] :  f) << 0; end 2'd1: begin t2_1[d[1:0] +: 2] =  b /  7 >>>  6; t2_1 =  $signed(r0); end endcase end end t2_2 =  (t2_2 ~^  d) <<<  (r0 /* x */ <  // y + z
  a); end begin t2_1 =
 a >  h
&&  c ~^  t5'(s3); begin if (g) begin t2_1[13:6] =  (r0 ^  e)
===  a *  (h >>>  3); end else begin begin if (e ? 5'sh17 %  5'd9 %  4'sd5 :  $signed(12)) begin t2_1 =  t2_1 %  1 >=  {2{a}}; t2_2 <<= {12'(s3), d, 11'(^ k[39:39] %  3'sd2)}; end else begin t2_0 =  t2_0 *  (r0[4] *  8'd223) &  (t2_1[15:15] ^  t2_1) >>  k; end end t2_0 =  c <  (s3 <=  t2_2); end end end t2_0 =  b &  (s3 &&  d[1:0]) ? - (~ h) :  33'd5457432824; q2 <= (g &&  d ? {h[31:30], e} :  32'sha1da5c9) ? ~& (s3
^~  c[c[1:0]]) :
       h[17] ===  a !=  b ; end
  always @(negedge clk) q3 <= e[7] &&  e;
endmodule
