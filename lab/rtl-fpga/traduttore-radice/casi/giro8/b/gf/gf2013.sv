module gf2013(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output [32:0] q1, output [12:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [7:0] x, input signed [7:0] y); reg signed [8:0] t; t = y <  - s3 <=  g[c]; t[2:1] =  {7'(f[6:0]), f[2:2]}; begin if (e) begin casez (d[7:5]) default: begin begin if (f[5:4] <<<  g[5:2] ==  b) begin t[6] =  s3 <   (h[17:0] == 
t ? e ==  e[1:1] :  a ==  20); t[3] =  x; end end end 3'b010: begin begin if ((x ==  s3) // y + z
  <<<  8 ==  (PS ==  b
? t[4] : // y + z
   t <<<  s3)) begin t[0] = // y + z
   ~& a &&  (t[7:6] %  5'd9 ? t :  2'b1); t =  h; end else begin t >>= g >>  1 |  k !=  e +  k[22:18]; t =  ~| (d +  /* x */ (g[c] // y + z
  ^~  f)); end end t =  (x[c[2:0]] <=  e ? y *  a :  g) ^  f[5:4]; end -2: begin begin if (x[4:1] ? (2'd2 >  33'sh9d169f0b) %  8
: /* x */  3) begin t[1:0] |= 5'd11; t =  d; end else begin t -= {1{g}}; end end end 3'b?1?: begin t =  ~ y ^~ 	(3'd5 ? c :
 h); t =  a; end endcase end end f0 = h[26:1]; endfunction
  function automatic signed [3:0] f1(input [10:0] x, input signed [7:0] y); reg signed [15:0] t; t = {g, PS} &  e	===  8'b1011010; begin if (e) begin begin if ({y}) begin t[15:3] *= d[7] &&  /* x */ h; end end end else begin begin begin if (e<<<  e &&  (x  || b /  4)) begin t |= c[3:3]; end else begin t <<= d[3]; end end begin if (f >  (b ? h :  $signed(8))) begin t =  | (8'b10110011 ^  'h7) ==  {c, x}; end else begin t[13:3] &= {h}!=  b; end end end end end t[8] =  & e; f1 = y; endfunction
  always @(negedge clk) q0 <= + /* x */ ((e ? k :  h[26:24]) ? h : 7);
  wire signed [19:0] w1 = {11'(e[d[2:0] +: 2])} >  d;
  assign q1 = b <<<  (f[11:11] ? '1 :  d)  &&  (k ||  8'sh2d <  f);
  wire signed [35:0] w2 = (f ? {12'(f), f, 10'(h)} :  a) &  b ==  f !=  /* x */ g;
  assign q2 = (w1[11:3] ||  16'd33747) /* x */ %  4 %  1;
  always @(negedge clk) q3 <= ! (~^  PS);
endmodule
