module gf123(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [7:0] q0, output reg signed [32:0] q1, output reg [32:0] q2, output reg [31:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [35:0] w0 = a %  3;
  assign q0 = g[d[3:0]] ||  d ^  (33'd1201427204
? e :  c[3:3]);
  logic [7:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else begin if ({k, d, c}) begin r1 <= /* x */  c+  k; r1 <=  a &  |	f[d[2:0] +: 3] /  4'sd5; end end
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic signed [31:0] t2_0 = (w0 /* x */ ^~  c) <<<  r1; automatic shortint t2_1 = ((9 || 
      20) <   r1[1:0]) +  ^ g[7:0]; automatic logic [6:0] t2_2 = | b; begin t2_1[c[1:0] +: 2] *= signed'(signed'(k) &&  t2_0); t2_2 += ('1 /  4'sd5 ||  k)
>>>  9; casez (c) 4'b0???: begin begin if (unsigned'(^ c) ? b <<  7 !=  h[3] :  t2_0) begin t2_1 =  w0[a +: 2] <=  (t2_1  ? c :  s3) /* x */ ^~  ((t2_0 || 	h) |  t2_1); end end end 4'b??00: begin t2_2 =  h &&  d <<<  2; end -1: begin t2_2 =  $signed(t2_1); case (s3) -3: begin t2_0 =  ~& (a ? e[7:6]
      :  f) <=  (t2_2 ^  f ||  a); t2_1 =  r1[s3]; end -2: begin t2_0[31:1] =  & t2_0[a +: 2] >>  6; end endcase end -2: begin begin if (1'b1 /* x */ +  k[a +: 1] ? (8'sh78 ||  r1[6]) &&  g >  d :  r1) begin t2_0 >>>= ~ (-	(d <  f)); t2_2[6:3] =  ('h2 & 
r1 |  r1) /  4'sd5; end else begin t2_0[8] =  e %  5'd9 &  w0 ? $signed(b) ^~  h[27:26] :  33'b111100001000110101111100011110001; end end t2_0 =  $signed({4'(a), 3'(16'd56825 <  t2_2)}); end default: begin t2_1 =  {PU} <  19; t2_0 =  ~| (t2_0 ^ 
$signed(g)); end endcase end t2_1[14:11] =  b; q2 <= ~ c ; end
  always @(posedge clk) begin : b3 automatic logic signed [11:0] t3_0 = ~ c; automatic logic [0:0] t3_1 = 33'sh5c36786; automatic byte t3_2 = b; t3_2 |= k[38:38] >>  0 >>>  0; t3_0[7] &= w0 ? - (s3 /* x */ ? s3 :  c) :  c[1]; q3 <= r1 ; end
  reg [7:0] m4 [0:7]; always @(posedge clk) begin if (&  (r1 ? c[3] ? f  :  a :  s3)) m4[g[10:8]] <= w0; q4 <= m4[s3] * d; end
endmodule
