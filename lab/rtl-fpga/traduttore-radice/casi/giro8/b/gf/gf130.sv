module gf130(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg signed [63:0] q1, output reg [0:0] q2, output reg [12:0] q3, output reg signed [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [3:0] x, input [2:0] y); reg [8:0] t; t = {PS, x[3:1], PS}; case ({a, b}) 2'd2: begin t ^= int'(e[5:4]); end 3'd3, 2: begin t[c[1:0] +: 2] =  4'({d}) ||  32'b10110000110010000111000001110; begin if (d ===  h ==  s3 // y + z
  >  f) begin begin t &= $signed(y !=  k) // y + z
  || 
      g; end t >>= ~& (c[3:1] >= 
      f) -  (x<<  3 ? y[2:1] :  x[c[1:0]]
      *  e[7:4]); end else begin t[2] =  b +  9'd279 >=  {2{y}}; end end end 2'd2: begin t =  f[4] *  (g /* x */ ? g :  a) +  h[27:9]; t =  {d} &&  b
>>>  2; end default: begin t =  {h, y, b}; end endcase f0 = {f[8:7]} ^~  '0 ^  c; endfunction
  bit signed [9:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 1; else r0 <=  ~^ {f, d};
  always @(posedge clk) q0 <= r0;
  reg [6:0] w1; always @* begin w1 = g; begin if (c ? h /  1 :  k[26:21]) begin case (e[1:0] + 1) 0: begin w1[2:2] |= ((r0 &&  g) ===  a // y + z
  <<  w1)  %  4; begin w1 &= 3'sh2 ~^  d; end end 2: begin w1[6:0] =  & f[11:1]; end 3: begin begin w1[5] =  + (f & ! d); w1[5:5] =  (g &&  r0[s3 +: 1] %  8) ==  d; end end 2: begin w1 =  c[2:0]; begin w1 &= (a ? r0 *  g[6:4] :  int'(e)) ^  {1{f}}; end end endcase begin if (+ (unsigned'(w1) ===  (s3 // y + z
  ^~  a))) begin begin w1 |= s3 <<  0; w1 &= g; w1 =
       - k[23]; end end end end else begin case (s3) 3'd4: begin begin if (e[d[2:0] +: 3] *  ((f ? g :  k[c +: 2]) *  ^ s3)) begin w1 =  k[28:4]; end end end 3'd1: begin w1[6:3] =  (a &  r0[6] <  d[5:5]) >>   ({1{PU}} |  b); w1 =  s3 ~^  k[17:9]; end 1: begin w1 *= w1 ~^  ! $unsigned(k); end 3'd3: begin casex (d[7:5]) 3'b1x?: begin w1 =  h[20:12]  %  1; w1 =  $signed(d) /  2; end 3'b100: begin w1 =  {5'(3'sh5 <  h), s3}; end 3'b??x: begin w1 =
 a; w1 =  e /  // y + z
  7 <<  3; end 3'b10x: begin w1 >>= & (a	|  8) &&  (a /* x */ >>>  0 ? d : // y + z
   b); w1 =   d <=  c /  3'sd2 ? a :  b /  2; end default: begin w1 <<<= h ? f ^~  ~ h :  g[14]; end endcase end default ; endcase end end end
  always @(posedge clk) q1 <= w1;
  always @(negedge clk) q2 <= w1[4:4] *  (a >=  (g >=  b));
  always @(posedge clk) begin : b3 automatic logic [32:0] t3_0 = a |  g ? (b ? a :  w1) ===  h[17:0] :  a ||  g[12] <<  9; begin if ({3'(9'sh6e <=  f), r0[9:9]}) begin t3_0[14] <<= | (r0[s3 +: 4] |  r0[9:9]) %  8; end else begin t3_0 =  k[33:0] %  2%  3'sd2; end end begin if (signed'(g) <<<  8) begin t3_0 *= d[7:7] /* x */ <<  ((s3[2:2] >   16'shc4b8) <<  2); end else begin t3_0 =  & (b >>>  2
<<  (8'd223 !=  f)); t3_0 >>>= a; end end q3 <= + (~ d[7:5]) ; end
  logic signed [7:0] w4; always @(*) begin w4 = & $signed(e) /  3'sd2; begin if (({a} ? c
      :  g[15:15])  ? t5'(w1) :  d[7:5]) begin begin if ($unsigned('ha6 &  r0[9:7]) &  d[6:1]) begin casex (d[7:5]) 3'bx0?: begin w4 =  (b ^  3) /* x */ >=  (s3 ? e[d[7:5]] :  g) ^  g /  16; w4 += {c}; end 4'd4, 2: begin w4 =  s3 &&  (4'(w4[d[7:5]]) ? k :  $signed(k)); end 3'bx10: begin w4[3] ^= b === 
      (e	? a :  w1 ==  w4); end 3'bxxx: begin w4[1:0] =  w4[3:2]; w4 =  b; end default ; endcase end end end end end
  always @(posedge clk) q4 <= w4;
endmodule
