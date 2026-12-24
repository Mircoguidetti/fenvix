module gf2068(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [3:0] q1, output reg [7:0] q2, output [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [3:0] x, input signed [7:0] y); reg [8:0] t; t = d ? (b ~^  s3) -  f[7:4] :  ~ /* x */ (t
      +  x); t += a ? b :  a; f0 = y[6:5] <  t; endfunction
  function automatic [9:0] f1(input signed [3:0] x, input signed [7:0] y); reg signed [8:0] t; t = a == 
e !=  a ===  (g[14] %  1 ? 0 :  e ~^  f[s3 +: 3]); t[2:0] &= e[5:1] &&  h; t[3] =  (t ? a :  b) +  4'd8 ^~ 	byte'(s3[2:2] - 
      h); f1 = ~^ (g *  d[5:2]  &  h[27:2]); endfunction
  logic signed [11:0] r0 = 1;
  always @(posedge clk) begin r0 <=  PS; q0 <= r0 + 1; end
  reg [7:0] m1 [0:7]; always @(posedge clk) begin if (4'(10) !=  /* x */ (h // y + z
  %  5'd9
&  a)) m1[s3] <= e; q1 <= m1[h[2:0]] * d; end
  always @(negedge clk) q2 <= 2'd0
<<  4 >>>  b;
  wire [19:0] w3 = {c, PU};
  assign q3 = ^ 3'sh0 ^  k;
endmodule
