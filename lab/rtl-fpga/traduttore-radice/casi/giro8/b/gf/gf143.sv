module gf143(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [63:0] q1, output reg [63:0] q2, output reg [31:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input signed [2:0] y); reg [8:0] t; t = g[d[2:0] +: 2] &&   & PN <=  (f &  a); case (d[7:5]) default: begin t[7:6] =  $signed(a %  2 >>>  k); end 4'd10, 2: begin casex (d[7:5]) 3'b0?x: begin t = // y + z
   y	-  (x &  17)  ==  x // y + z
  <  16; t =	 ~| $unsigned(h); end 0: begin t[8:6] =  (e[c[2:0]] ? a :  e[4:4]) >  (b / 5 ===  k); end 3'b1x?: begin t =  {PU}; begin t |= (g <<  9 |  t
      <<<  0) -  + e; end end endcase begin if ($unsigned(s3)) begin begin if (^ x) begin t[8:7] =
 $unsigned(a) >=  8'd82; end else begin t >>>= + s3[2:1]  >>  s3 /* x */ ? b -  e + 
a :  d? d :  a; t =  ! ({6'(h[24:4]), t} // y + z
  <<  0); end end end end end -2: begin begin if ($signed(- s3 |  (c | c))) begin t[2:0] = // y + z
   (a >>>  x	||  x <=  g) * 	b; t =
       g; end end t =  - 19 ^  // y + z
  $unsigned(f); end -3: begin t =  & ('0 ~^  h) ==  $signed(~& b); casez (d[7:5]) 3'b110: begin t[8:3] =  $signed({b, d, a}) <<  5; begin if (x ==  g) begin t =  {f, 10'(e)}; end else begin t[0] =	 16'd35257 ^  (s3 <<<   4) /  1; end end end default: begin t[5:4] =  (d
      ~^  $signed(d)) !=  - (+ f[8:5]); end endcase end 7: begin begin if (t) begin t >>>= (c ? s3[2] :  k | 
k) &&   (a ||  e); end end begin if (| e &&   h) begin t =  ~& t; t[6:6] =  a~^  // y + z
  c; end end end endcase case (d[7:5]) 3: begin t <<= (t ^  y // y + z
  ^ 	$signed(c))
      &  c; casex (d[7:5]) -3: begin begin if (s3/ 	16) begin t &= ^ (c *  b); t >>>= int'(y[0] !=   f) <=  16'b1111011000011000; end end end default: begin t =  g[7:4]; end endcase end endcase f0 = b >  (t !=  f); endfunction
  logic signed [32:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PU; else begin begin if (int'(e[6]) ||  {PS}) begin r0 <=  f0(c[3:2] <=  d, e[5:4] /* x */ !=  /* x */ e) ~^  e & 	(g
^~  a); case (d[7:5]) 4: begin r0 <= /* x */  9'(a); r0 <=  g[c] *  {k} ||  d
===  f; end default: begin r0 <=  f0(k[d[2:0] +: 2]
      >>>  0, e[3]); end endcase end end r0 <=  e[d[2:0] +: 2] <<<  8 |  s3 <<<  4; end
  always @(posedge clk) q0 <= r0;
  reg [69:0] r1;
  always @(posedge clk) begin r1 <=  (d ||  e <=  b) >>>  5; q1 <= r1 ^ d; end
  always @(negedge clk) q2 <= $signed(f);
  reg signed [3:0] m3 [0:7]; always @(posedge clk) begin m3[s3][1:0] <= (| k |  /* x */ c[2:2]) &  a; q3 <= m3[c[2:0]] * d; end
  bit [5:0] r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= 0; else r4[4:3] <=  c ? $unsigned(g) ===  r0[12] :
 f *  // y + z
  f ^~  9'(d);
  always @(posedge clk) q4 <= r4;
endmodule
