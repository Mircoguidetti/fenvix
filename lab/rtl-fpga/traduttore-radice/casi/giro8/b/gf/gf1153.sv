module gf1153(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [32:0] q1, output reg [0:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [10:0] x, input signed [7:0] y); reg [4:0] t; t = $unsigned(c[c[1:0]] &&  x); t -= ~^ (s3 <<<  3); begin if ({12'(PU), h, 6'(g)}<  {s3, 1'(2'b10), a} /  4) begin t[4:4] <<= c; t -= y; end else begin t[4:1] |= y <=  g; t >>= (9'd342 ? f >>>  6 :	 '1) >>>  3; end end t =  - (k
>  x) <  /* x */ s3; f0 = $unsigned(x[5:0] /* x */ ||  17); endfunction
  function automatic signed [7:0] f1(input signed [10:0] x, input [7:0] y); reg signed [15:0] t; t = ({y, 9'(c)} ^~  b)
>=  b; t[11:8] &= t; t[13:12] -= x *  (k[22] /* x */ ^  h) -  k; t[14:0] =  (9'sh31 ? t[s3 +: 3] :   8'b10001010)	*  9'b11000110; if (s3[2:2] > 
~& (g[12:8] /  5'd9)) return y[6:5] >>> 	7<<<  (g[11:11] >=  g) -  b; return t; endfunction
  logic signed [11:0] r0 = 0;
  always @(posedge clk) begin r0 <=  f1(f, c >=  g +  5'd8); q0 <= r0 ^ d; end
  logic [30:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1 <=  f[s3 +: 2];
  always @(posedge clk) q1 <= r1;
  logic signed [15:0] w2; always_comb begin w2 = (f[a +: 4] ^~  k) -  ((f ===  /* x */ d[5]) >=  k); w2[15:7] <<= signed'(r1 ==  2'd0 &  // y + z
  + k); end
  always @(posedge clk) q2 <= w2;
  reg signed [47:0] r3 = 0;
  always @(posedge clk) begin begin if (k <<<  6 /* x */ ^  ((k[32:17] ? r1[a +: 4] :  d[6:5])
|  w2)) begin r3 <=  f1(f, r1[26:25]); end else begin r3 <=  r0 /  2 &&  (b <<<  0) // y + z
  %  5'd9; end end q3 <= r3 + 1; end
endmodule
