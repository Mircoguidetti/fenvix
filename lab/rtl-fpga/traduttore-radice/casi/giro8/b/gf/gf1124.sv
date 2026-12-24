module gf1124(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [3:0] q1, output reg [3:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input signed [2:0] y); reg signed [4:0] t; t = (a <  /* x */ e[7:7]) >>>  8 <=  ~^ (s3 +  g); t =  3'sh2 -  (d[3] >>>  ^ 4'sh0); begin if ($unsigned(a)) begin t =  (f ^~  x) -  (h[g[4:0]] ? t // y + z
  :  y) /  8; end else begin t =  a; t =  t ||  9'd174; end end if (s3 ? $unsigned('h0) :  k <=  s3) return y >>>  2; return t; endfunction
  function automatic [3:0] f1(input [10:0] x, input [7:0] y); reg signed [4:0] t; t = ~ ((d[7:6] ? f :  x[10:3])<<  0); t =  t ? g[d[3:0]] ^  s3 <<<  6 :  33'd7380284820 /* x */ |  x[a +: 2] ? t[3:3] +  y
:  f; if ('h61) return $unsigned(y ? d * 	t : // y + z
   e); return t; endfunction
  reg [0:0] r0;
  always @(posedge clk) begin r0 <=  4'b1010; q0 <= r0 ; end
  always @(negedge clk) q1 <= 20'(33'b1101101001101111111000111010001) >  r0 *  (a // y + z
  ==  k[21]);
  byte r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else r2[6:3] <=   {a};
  always @(posedge clk) q2 <= r2;
  reg [15:0] m3 [0:7]; always @(posedge clk) begin m3[g[10:8]][7:0] <= f0(s3, s3 // y + z
  && 	f[a +: 2]) ? 16'd33647 :  unsigned'(f); q3 <= m3[c[2:0]] >>> 1; end
endmodule
