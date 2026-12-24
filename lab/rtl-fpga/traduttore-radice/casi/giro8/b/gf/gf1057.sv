module gf1057(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [7:0] q1, output reg [0:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input signed [2:0] y); reg [4:0] t; t = 4'({t, 4'(t), d[d[7:5]]}  -  f); t ^= t[1:1] >  b ~^  k[d[2:0] +: 3] >>> 	2'sh3; t[4:4] =  'h27add5c9>=  (b ^  g) ~^ 
k; t[4:4] =  20; if ((k ===  a) <<<  $signed(18) >   (b <  s3[2]  ===  {2{6'(f)}})) return b; return t; endfunction
  reg signed [11:0] r0;
  always @(posedge clk) begin begin if (g[d[3:0]]) begin r0[10:10] <= (f +  b) %  7; r0 <=  ^ 4'(4 ||  d); end else begin begin if (a) begin begin if (|  {h, f, PU}) begin r0[d[1:0] +: 1] <=  $unsigned(b -  b <=  c); end end end end end end q0 <= r0 + 1; end
  reg [7:0] m1 [0:7]; always @(posedge clk) begin m1[c[2:0]] <= c? 8'b11101000 &  b	: // y + z
   (e[c[2:0]] >= 
      k) /* x */ %  5; q1 <= m1[s3] * d; end
  always @(posedge clk) begin : b2 automatic logic [15:0] t2_0 = & b; automatic logic [2:0] t2_1 = (& 3 ? c // y + z
  :  f /  3) <<<  8; automatic logic [31:0] t2_2 = {b, 8'(g), g[c +: 4]} &&  {r0} != 	b; begin if ((g ? g : /* x */  e) -  (s3 >=  d[s3])) begin t2_1[1:1] *= c[3:3]	? a :  s3; end else begin t2_0 =  r0; casex ({a, b}) default ; 2'b?0: begin t2_2[30:13] <<<= d[7:7]; end 2'bxx: begin begin if (byte'(6)) begin t2_0 =  {t2_2}; end else begin t2_1[1] <<= (d &&  f) %  4 &  (k ? {d, 5'(k), d} :  t2_1); t2_1 <<<= ~^ (g // y + z
  ^~  ~| 4'd9); end end end 2'bx?: begin t2_0[d[1:0] +: 3] =  int'(t2_0[13:11]) >>  t2_2 -  t2_0 ? 16'b1111000101101011 : |
      s3; end 2'b0x: begin t2_2 =
 {PU, c}; end endcase end end begin if (t2_2 ? t2_1 ? t2_1 :  b :  {t2_2, c, c}) begin t2_0 =  s3 // y + z
  /  3'sd2; end end t2_1 =  ~ $unsigned('h7abeab37) ? g >=  4'd0 :  d; q2 <= {PS, t2_2, PU} ; end
  reg [3:0] m3 [0:7]; always @(posedge clk) begin m3[s3] <= ~^ f >=  $unsigned(d[5:2]); q3 <= m3[h[2:0]] * d; end
endmodule
