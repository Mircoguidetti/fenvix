module gf2052(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [31:0] q0, output reg signed [32:0] q1, output reg [63:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [7:0] x, input signed [2:0] y); reg [8:0] t; t = + (e >=  y[2:1]) && b ^~  (y ~^  b); begin if (s3 <  g) begin t =  s3; t =  16'shc81 ^~  'h32 <<<  b; end end t =  b; f0 = f >>>  2; endfunction
  function automatic [3:0] f1(input signed [3:0] x, input signed [7:0] y); reg signed [8:0] t; t = e <=  k <  (x /* x */ <<<  6 |  g); t =  (4 -  b ? {h, s3[2:1], 10'(t)} :  g)
~^  a; begin if (f[c +: 1]) begin begin if (a /  2) begin begin t =  ~ 3'sh4; end begin if (k ==  ! g <<  7) begin t[d[1:0] +: 2] = ~& (s3 ==  9'(x[3:2])); t -= h; end else begin t =
       ! (a & 
      s3 === 	h); t =  |(s3 /  1); end end end else begin begin if (- (s3[2:2] %  1) -  e) begin t =  $signed($unsigned(h) ||  (s3 ? 33'b110101010011100111001001110100	:  e[6:1])); end else begin t = e; end end t[6:6] =  e ? {f[11:2], 3'(x), x} :
       t[0]; end end end else begin t =  a /* x */ >  /* x */ b ===  g *  g; t >>= (9 ? b :  t)
      >>>  3; end end begin if ((t[d[2:0] +: 1] ? $unsigned(k[21:2])  :  x ^~ 	b) &  ~|
e[5:4]) begin t <<<= ~ a; begin if ((t[a +: 1] ? s3 :  d[7:5]) ? PS |  (c ? h :  f[6:4]) :  y ==  d[d[2:0] +: 3]) begin t[7:4] |= - (~| c); t[0] <<= {3'(t)} >>>  ((g  ? s3 :  k) <<<  8); end else begin begin if (b +  20'(k[19] >>>  2)) begin t >>= PI /* x */ /  1 !=  (b <<  2 &&  f[d[2:0] +: 1]); t =  PU // y + z
  ~^  b  -  {PS, PU, a}; end else begin t[4:4] *= h ==  ~ d |  f; end end end end end else begin t =  h /  7 // y + z
  %  8; end end if ((g ^  b) %  5'd9) return d; return t; endfunction
  wire [7:0] w0 = f[12:8] +  + d;
  assign q0 = (c <<  5 ~^  d) >  (f[11:6]
>=  e[6:1]);
  logic signed [30:0] w1; always @* begin w1 = {w0, 6'(w0)} -  g[c]; begin begin if (s3 // y + z
  >>  2? k *  ^ /* x */ g[15:15] :  $unsigned(- 33'b110110100100111100100011100100000)) begin w1 *= k~^ {7'(h), 10'(b <<<  7), 7'(8'sh4b >>>  0)}; w1 =  w0 *  (w0 %  4); end end end begin w1 <<= c >>>  6; w1[c[1:0] +: 2] =  b; end end
  always @(posedge clk) q1 <= w1;
  logic [3:0] w2; always_comb begin w2 = !  f[10:3]; w2 =  w0 >=  t5'(s3 *  b); end
  always @(posedge clk) q2 <= w2;
  always @(posedge clk) begin : b3 automatic byte t3_0 = w2[c[1:0]] >  4'({d}); automatic logic [3:0] t3_1 = a >>  6; t3_1 <<= w0[7:7] <=  h <  f !=   ^ t3_1[3:3]; t3_1 =  g; case ({a, b})  4: begin t3_0 =  ~& {6'(w2), c, e}; end endcase q3 <= c > 
(h[26:22]	? w2 :  t3_1) /  2 ; end
endmodule
