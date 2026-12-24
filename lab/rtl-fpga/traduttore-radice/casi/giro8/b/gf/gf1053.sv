module gf1053(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [7:0] q1, output reg [32:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input [2:0] y); reg [4:0] t; t = 20; begin if (t) begin begin t =  + (y ==  a <<<  2); end t =  33'b110100010100111111001101100001111
      <  (11 ? a <<<  9
      :  16'sh4c0a ||  g); end else begin t[2:1] += {2'(x >>>  0 ===  (a ? x[d[7:5]] :  c))}; end end f0 = | // y + z
  (h
      >= 
      c[c[1:0]]); endfunction
  always @(negedge clk) q0 <= $unsigned(PU >  9'sh67);
  reg [15:0] w1; always @(*) begin w1 = s3 ^  (h /* x */ &&  e[7] // y + z
  <<  // y + z
  5); casex (c) default ; 3: begin w1 =  (g |  PU)
<   (w1[c] ? b :  33'b100100100010110111001001011011001 <<  6); end 4'b10?0: begin begin if (b <=  & (10 ^  c)) begin case (d[7:5]) -2: begin w1 <<= 11 <  e ==  (e
>=  h) -  {6'(w1)}; w1[11:9] ^= 2'sh3 -  d[0] ? & b <<<  8 : g; end 3'd4: begin w1 *= h ? h[24] >>>  5 /* x */ :  {e, PS, c}; w1[15:13] =  w1; end 4'd4, 2: begin w1[c[1:0] +: 2] =  $unsigned(g ^  g[d[3:0]]); w1 =
 (g <<  5) /  8; end 3'd3: begin w1 =  ((k
? 9'd119 :  e)? g / 16 :  b -  g) || 
5'sh10 &&  w1[15:13]; w1 += '1 >=  c -  (a ^~  g); end default: begin w1[11] <<<= a *  // y + z
  (h *  (c <  a)); end endcase end end w1 = (f ? w1[7:0] :  e[5]) >  ({PS, b, d}
      ? w1 !=  32'd4024729097 :  e); end endcase w1 =  k[14:6] ||  (h ? d :  s3); end
  always @(posedge clk) q1 <= w1;
  reg [7:0] r2 = 0;
  always @(posedge clk) begin begin if (c /  3'sd2) begin r2 <=  a; case ({a, b}) 3'd1, 1: begin r2[7:4] <=  f ^~  k ^~   ~ k ? ~| 33'b111000101110111000001111100001001 :  d; casez (e[1:0] + 1) default: begin r2[3] <=  ~|
(! ('0
      <  w1)); end 0: begin r2 <=  s3 /  7; r2 <=  k[7] < 	d ^  g; end 2: begin r2 <=   c; r2[4] <=  k; end 2: begin r2 <=  a <<  3; end 2: begin r2 <=  k ==  h +  w1; r2 <=  s3 -  e <<<  7; end endcase end default ; endcase end end q2 <= r2 ^ d; end
  reg [3:0] m3 [0:7]; always @(posedge clk) begin m3[c[2:0]][1:0] <= g; q3 <= m3[s3] >>> 1; end
endmodule
