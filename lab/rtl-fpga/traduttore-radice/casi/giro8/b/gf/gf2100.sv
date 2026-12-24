module gf2100(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [7:0] q1, output reg [31:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [10:0] x, input [7:0] y); reg [8:0] t; t = {4{4'(b)}}; begin if ((y ^  g[12:11]) >  h) begin t[8:7] =  {a} ? s3[1:0] :  $unsigned(4'sh7) &  h // y + z
  <<< 
4; t[8:7] += {PU, 9'(~^ y[c[2:0]])} ===  f /  5'd9 // y + z
  <<<  5; end end begin if (e	%  5'd9) begin t =  (b %  8 >=  t5'(k[18])) +  (e ===  e); end else begin t ^= x[a +: 4] >>  0; end end f0 = h[g[4:0]] ? b
      >=  e[3:2] :  {7'(5'd10)}; endfunction
  function automatic signed [3:0] f1(input [7:0] x, input [7:0] y); reg signed [15:0] t; t = f; t <<= (a|  k)
      - 
k <  (20 %  7 // y + z
  ? a ? c :  s3 :  g); case (s3) -2: begin t =  x >>>  4; end 3'd6: begin t[10:7] &= (f ? f : // y + z
   PN) <  e; t[12:8] =  x; end 3'd3: begin begin if (33'd4428239962 /  3'sd2  +  t5'(~|	c)) begin t =  d[2:2]; end end t *= y ~^  c[c[1:0]] * 
b; end default ; endcase t >>>= b *  b *  // y + z
  unsigned'(16'd59202 >>>  t); f1 = d <  ~& (t[8:3] <=  s3); endfunction
  reg signed [3:0] m0 [0:7]; always @(posedge clk) begin m0[g[10:8]] <= c[3:3] >>>  3; q0 <= m0[c[2:0]] * d; end
  always @(posedge clk) begin : b1 automatic logic signed [69:0] t1_0 = s3[2:1] /* x */ ^~  ! (a ^~  g[c]); automatic logic [0:0] t1_1 = b <=  e[3:1]; automatic logic [2:0] t1_2 = (b <=  e &  b)==  ~ (a &  a); begin if (! (e[1] <=  k) !=  t5'(17 ? e :  f)) begin t1_2 >>= t1_1 === 	g >=  8'd140; end else begin casez (c) 4'b011?: begin case (c) 7: begin t1_0 =  h; end 2: begin t1_0 =
 g[9:8]; end endcase end default: begin begin if (h[14:14] -  (e  % 	3 ^~  (c[3] // y + z
  ? a :  a))) begin t1_1 =  e << 
      6; t1_0[27:22] =  (t1_1 ^~  (a
^~  h)) <<<  8; end else begin t1_2 >>>= b; end end end endcase t1_0[38:24] |= (f<=  f ==  e)
      <=  s3[2:2]; end end t1_2[1:0] =  t5'({4{k}})
<<<  4'(8'b1000011); begin t1_0[c[1:0] +: 4] =   ^ c[1] >>  2; t1_0[6] ^= ((s3  &&  9'd316) &  t1_0!=  d) <<  0; begin if (a) begin begin if ((a ||  a) *  d[c +: 3] -  e[a +: 2]) begin t1_2[0] >>>= $signed(t1_1); end end t1_2 =  -	3; end end end begin if ((d ^~  f ? e :  d) >>>  3) begin t1_2 =  (s3 *  a ~^  h) ==  t1_1 >>>  2; begin begin t1_2 = {e[6:4]} ? t1_1 : // y + z
   t1_0 >>  3 // y + z
  ? f[6:6] :  c[2:1]; end begin if ({PS, e}) begin t1_2 =  32'd4087649121 ||  s3[2:2]; t1_1 *= ^
t1_1; end end end end else begin t1_1 =  int'(e) ? f :  ^ b /  5'd9; end end q1 <= 4'(PN ~^  b) &&  {1{PU}} ; end
  always @(negedge clk) q2 <= s3[0:0];
  reg [31:0] m3 [0:7]; always @(posedge clk) begin m3[d[2:0]] <= b; q3 <= m3[c[2:0]] * d; end
endmodule
