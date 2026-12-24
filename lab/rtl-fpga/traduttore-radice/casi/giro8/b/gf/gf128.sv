module gf128(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [32:0] q1, output reg [32:0] q2, output reg [7:0] q3, output [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input [7:0] y); reg signed [8:0] t; t = a >>>  2; begin if (c >>  x[c[1:0]] >  g[11]
      |  $unsigned(d[5:5])) begin begin begin if (unsigned'(s3) ||  // y + z
  (k ? a :  e)) begin t >>>= {12'({4{k}} >>  a)}; end else begin t =  $signed(d) <=  h[30:13] <<  s3 &&  /* x */ k >=  (d <=  e); end end end begin if (a) begin t[1:0] += ~ // y + z
  (b &  8'd241); begin t =  4; t -= ({1{e[c[2:0]]}} |  $unsigned(a)) ==  16; t =  ^ // y + z
  k; end end else begin t =  x <<<  7 ||   3; t[5] =  g |  k ||  20'(x /  3'sd2); end end end else begin begin begin if ({s3, PU, 5'(33'b100101100101001101111011000001001)}) begin t[5:3] -= (a ? a  >>>  3	: /* x */  x[2:0]) <  (! '0 &  c >>>  d[2]); end end end end end t[6] =  ! f <  (h ^~  + g); if (c[c[1:0]] ||  (c <=  s3) -  {PS}) return {4{f[6:5]}} %  /* x */ 5; return t; endfunction
  reg signed [7:0] r0 = 0;
  always @(posedge clk) begin r0 <=  | s3; q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic [0:0] t1_0 = (r0[7:3] ||  f[5:4]
*  // y + z
  d) ^~  s3 +  e >>>  6; automatic logic signed [2:0] t1_1 = a /* x */ <=   (s3 |  1'd1); t1_1[1] *= b; t1_1 ^= s3; t1_1 =  t1_1; t1_0 += s3
^  $unsigned(t1_1[2:1] <<<  t1_0); q1 <= a ? e &  a :	 8'd16 <=  g ; end
  logic [30:0] w2; always @(*) begin w2 = d +  2'b1 |  (b |  g) ^~  d; w2[13] =  33'd1552158543 + (w2  ~^  h); begin if (a) begin casex (c[1:0]) 2'b?1: begin w2 <<<= h ^~  b; w2[12] =  a; end default ; endcase w2 =  (PN ^~  f /* x */ |  16'b1110101001111100) >>  {8'(9'(b))}; end end end
  always @(posedge clk) q2 <= w2;
  logic [0:0] r3;
  always @(posedge clk) begin r3 <=  a >>>  13 /  7 |  g[15:14]; q3 <= r3 ; end
  wire signed [19:0] w4 = k[d[2:0] +: 2] ||  {f, e, PS} |  a;
  assign q4 = f0(a *  c[c[1:0]], g[5:0]);
endmodule
