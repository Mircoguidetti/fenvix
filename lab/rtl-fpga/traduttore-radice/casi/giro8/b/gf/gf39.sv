module gf39(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [3:0] q1, output reg [31:0] q2, output reg [0:0] q3, output reg [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input [2:0] y); reg [15:0] t; t = (y[0:0] <=  s3 ^  ((e  ||  k) &&  20'(s3))) ==  unsigned'(20'(a)); casex (c) default: begin begin begin if (x[6:6] *  (14 !=  y <<  /* x */ 8) ==  15) begin t += h inside {6, [5:84]} |  k; t[14:14] =
       (a ==  f[s3 +: 2])
-  t ~^   g ? k[d[2:0] +: 3] :
       y; end else begin t[9:6] = /* x */  ~ y <=  {c, b} >= b; end end case (c[1:0]) -3: begin t[10] *= k &  // y + z
  c inside {5, [2:89]} ^~  '1; t[1:1] =  h[30:30] <=  16'sh9ed9 >  (y >  + h  >>>  s3); end default: begin t[c[1:0] +: 4] += ~ ((c ==  x) *  (x[s3 +: 2] ? PU
:  '1 /* x */ ^  g)); end endcase begin if (y &&  (16 ? d >  f[0] :  | g)) begin t[14:12] =  + e; end end end end 4'b1?11: begin t[11:10] <<= - 20; t[7:6] =  c inside {1, [5:59]}; end 4'bx?1x: begin begin if (~| (y %  4)) begin casez (c) 4'b0?10: begin t >>>= g <=  ~^ (12 ? b *  b :  e); t <<= (g inside {9, [5:22]}) >>  k; end 4'b??10: begin t[15] =  c; end -1: begin t[8:7] =
       (t <  c
^~  d ===  (e ? s3 :  e)) %  1; end 4'b1100: begin t = /* x */  14 ===  y; t =  ((~|
      k
      ? ! h :  a == 	t) >  y) *  x; end default: begin t[8:2] -= y ==  ($unsigned(a) <=  f[11:10] &  g); t =  e[6:2] <  (f <  k) &  1; end endcase t =  ~& (b ===   c[c[1:0]]) /* x */ <<  2 ^  (f ? + (g[9:6] +  y) : /* x */  t inside {2, [1:75]} ^  s3[1:1]); end else begin begin if (y
      ===  d %  7) begin t[5:4] =
 b; end else begin t =  f inside {7, [1:90]}; end end casex (e[1:0] + 1) 4: begin t[d[1:0] +: 1] -= {g[d[3:0]], PS}; end 3: begin t[10:3] =  x  |  (x &  h[11] !=  b) <=  k %  16; end default: begin t =  t[11:4] +  (h ? PN :  g); end endcase end end t =  (s3[1] ? {3{PS}} : s3) <<<  6; end 4'b0???: begin casex (s3) default ; 4'd8, 3: begin t >>>= a <<  0; end endcase end endcase f0 = ~^ // y + z
  (int'(2'b0) ===  h[20])
      >>  (d ? $unsigned(t[s3 +: 2]) :  c); endfunction
  function automatic [7:0] f1(input signed [7:0] x, input signed [7:0] y); reg [15:0] t; t = g[s3 +: 2] ? h
==  e *  2 ~^  c[2:2] :  h *  t; t[11:9] =  f[d[2:0] +: 2]; t =  f /  2	^  x[3]  ==  c; if (d) return d[6:4]; return t; endfunction
  reg [47:0] w0; always_comb begin w0 = ~ ($signed(d) ^  (g <<<  b ? h[31:31] &&  k[s3 +: 1]
:
       h)); w0[0] = /* x */  b; end
  always @(posedge clk) q0 <= w0;
  logic [0:0] r1;
  always @(posedge clk) begin begin begin if (3'd3) begin r1 <= // y + z
   e ||  g; end else begin r1 <=  (13 <  e[c +: 4] ==  s3) <<<  4; end end end q1 <= r1 ^ d; end
  reg [15:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[d[2:0]][7:0] <= e; if (b) m2[d[2:0]][15:8] <= ! r1
-  (a <  f ^~  f[s3 +: 1] |  16'sh729f); end q2 <= m2[s3] >>> 1; end
  always @(negedge clk) q3 <= int'(((f &  32'd192414782) // y + z
  >  (e ===  b)) /  16);
  reg signed [15:0] m4 [0:7]; always @(posedge clk) begin begin if (a) m4[d[2:0]][7:0] <= (k ? g :  r1) |  w0[44:19]; if (b) m4[d[2:0]][15:8] <= ! e *  {2'(c[c[1:0]]), c} >>>  + a  >= (a >=  (g[2] ? 13 :  4)); end q4 <= m4[h[2:0]] >>> 1; end
endmodule
