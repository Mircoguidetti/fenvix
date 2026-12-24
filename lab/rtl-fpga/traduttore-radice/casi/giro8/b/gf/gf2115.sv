module gf2115_c1 #(parameter N = 1, parameter signed [5:0] K = 13) (input clk, input signed [3:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y - x;
endmodule
module gf2115(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output [23:0] q1, output reg signed [7:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [7:0] r0;
  always @(posedge clk) begin begin if (33'sh98974e24	? s3 <<  8 <<<  7 :  b) begin case (s3) -3: begin r0 <= /* x */  h %  1; r0[2:2] <=  k % 
      3'sd2; end -1: begin case (e[1:0] + 1) 2: begin r0 <=  a // y + z
  !=  ~| (e ? 5 :  h); r0[6:4] <= // y + z
   (f ? c :  f + 
      b)  <  (0 &  10)	<<<  6; end 0: begin r0[1] <=  - 2'd2 ==  e; end 4: begin r0[7:1] <= ~| e[c[2:0]]; end endcase end default: begin begin r0 <=  $signed((f[9:4] ? c
      :  b) >>  3'd3); end r0[6:4] <=  f[7]; end endcase r0[7:6] <= // y + z
   g[s3 +: 4]; end end q0 <= r0 ; end
  wire [3:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf2115_c1 u1 (clk, ~| (k[39:13] >>>  2), ~ e[c[2:0]] ==  b ? b /  7 :  (e[1] ? e :  r0) >>  6, z1, v1);
  reg signed [32:0] w2; always @* begin w2 = k |  h[d[4:0]]; w2 =  ! (b
      ==  a); end
  always @(posedge clk) q2 <= w2;
  always @(posedge clk) begin : b3 automatic bit [5:0] t3_0 = r0; t3_0[5:2] = {f, 10'(h ? e :  a), PU} != 
      ~^ e[4:4] >=  (a <=  h); begin if (s3 >=  'h2) begin begin t3_0[3:2] |= f >  h[22:8]; case (s3) 4'd14, 1: begin t3_0 =  9'(a); t3_0[3] =   w2 !=  PN; end 4'd0, 1: begin t3_0[5:3] =  (k >  '1 ? 18 :  ~ t3_0) /  2; end -1: begin t3_0[5:5] -= $unsigned(c); end default: begin t3_0[3:2] |= {10'(t3_0 %  8), 7'(w2)}; end endcase end t3_0 =  f ||  ~| r0 ||  (h ? t3_0 :  r0) <=  3; end end t3_0 ^= t5'(d[7:6] ||  d[7]); begin if (c) begin t3_0 =  b
      +  d ===  c; end end q3 <= (r0	-  a ? f[s3 +: 1]
      :  2) &  (g[8:8] ^  /* x */ w2
      &&  d %  4) ; end
endmodule
