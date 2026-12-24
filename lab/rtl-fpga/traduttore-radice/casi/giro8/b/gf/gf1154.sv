module gf1154(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [0:0] q1, output reg [7:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [3:0] x, input [2:0] y); reg signed [4:0] t; t = {4'(d >=  f), h, e[s3]}; begin if (20'(s3) ===  h[30:30]) begin begin if ((x[c[1:0]] -  1	+  c) /  2) begin begin if ($unsigned(b >>>  b -  h)) begin t *= & ({s3[2:2]} != (y !=  h)); t =  4'sh0; end else begin t =  $signed(s3) ===  $signed(16'sh4f17); t += (a ^~  1'b1) >>>  1; end end end else begin begin if (x) begin t += ~& 4 >= 
      ~ a !=   (15
      ^~  e -  e); end end t |= a; end end end end f0 = & (x +  a) >  & k[18:18]; endfunction
  reg [11:0] w0; always @(*) begin w0 = ^
      (15 -  c ||  f); begin if (w0[d[2:0] +: 3] !=  (e !=  // y + z
  g) |  a > 
g[14:1]) begin casez (c[1:0]) 2'b01: begin w0 =  16'she9a9 *  // y + z
  (e[d[7:5]] <<   d[s3]) <<  1; w0 =  ~ (!  g[c]); end -1: begin begin if (($unsigned(c[1:0]) ? b // y + z
  ||  6 // y + z
  :  a) *  (h[29:26] /* x */ -  2)) begin w0 =  c ? d ? f :  w0 :  {h, PU, 2'(w0[10:10])}; w0[6:4] =  d[1:1] <<<  3 ~^  signed'(d[c[2:0]])
      ||  w0; end end begin if ($unsigned(f
%  4'sd5)) begin w0 += b *  PU ^  f[s3 +: 2] ===  w0 /* x */ ? c[3:2] :  ! b; w0[9:3] =  signed'(e); end end end default: begin casez (c[1:0]) 2'b11: begin w0 =  {10'(a), b, 1'((k ? f[c +: 4] :  d[1]) +  a)}; end 3'd7, 2: begin w0 =  g <<<  c[c[1:0]] >=  a; w0 <<<= 4'(g[14:14]) <<  /* x */ 0 ^~  ~ h[23]; end 2: begin w0[c[1:0] +: 3] = // y + z
   'h190fa676; w0 =  d >>  8  <=   (g ^~  h[27:4] ? e +  s3 :  ~&
g); end default ; endcase end endcase begin begin if (& (k[34:29] ~^  $signed(c[1:1]))) begin w0[10] =  ((g ||  g) &&  g[11] ^~  b) <<  5; end end case (e[1:0] + 1) 2: begin w0 =
 g[8:8] ||  -
      s3 /  3; end 3: begin w0 =  h[8:7]; w0[11:11] =  ~ f0(w0, f); end default: begin w0 =  f // y + z
  ===  /* x */ w0[c +: 2] // y + z
  ^  (e ? d :  f ? 3 :  c); w0 =  {e[7:6], k[s3 +: 1]} * 	(h |  g[15:13] /  3'sd2); end endcase end end end end
  always @(posedge clk) q0 <= w0;
  byte w1; always @* begin w1 = k ? b :  h[18] -  // y + z
  3'sh6 ^  g[15:2]; w1[7:7] -= f[6:6]; end
  always @(posedge clk) q1 <= w1;
  always @(negedge clk) q2 <= w1 ? k :  ! w1;
  reg [6:0] r3 = 0;
  always @(posedge clk) begin case (c) 7: begin r3 <=  {s3}; r3[1:0] <=  c /* x */ ~^  (e |  h) <  s3; end -2: begin begin if (d) begin begin r3 <=  (f[11:11] /  1 ? c : // y + z
   s3) +  w0[c +: 2]; end begin r3 <=  ^ h ^~  e; r3[5] <=  b; end end else begin begin r3 <=   $unsigned(f); end r3 <=   g; end end end default: begin r3 <=  (s3>  f) %  3; end endcase q3 <= r3 + 1; end
endmodule
