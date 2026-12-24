module gf1116(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [63:0] q1, output reg signed [0:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [10:0] x, input [7:0] y); reg [8:0] t; t = 5'sh9; t =  {1{s3}}; if (! d) return + $unsigned(k); return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [32:0] t0_0 = (b ~^  k[5]) /  8 ? 8'b1010001 : // y + z
   s3[2] ||  e; t0_0[c[1:0] +: 1] =  + // y + z
  d[3] <<  1 !=  g; begin if ((b ~^  1'sh1) >=  9 ? g ===  32'd3201053755 :  '1) begin begin if (a >>>  0 ^~  5'sh13) begin t0_0[31:30] ^= t0_0 -  (b >>  5); end else begin begin if (a) begin t0_0 |= {b, h}; t0_0 =  f <<<  b ==  h[12] >  // y + z
  f; end else begin t0_0[31:27] *= (d ^~ 
a) <<<  d; t0_0 =  {5'({PU, a, h[28:24]} ==  'h511f4d17), k[7:6]}; end end t0_0[18:9] =   ^ ($unsigned(b) ? h[28:26] :  ^ a); end end end end q0 <= (s3 >=  e ^  s3) *  {b, b} ; end
  reg signed [15:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[d[2:0]][7:0] <= k; if (b) m1[d[2:0]][15:8] <= ({2{PS}}  <=  15) /  7; end q1 <= m1[c[2:0]] * d; end
  always @(posedge clk) begin : b2 automatic logic [3:0] t2_0 = (a <=  s3[2]) *  (k[28:25]
? h :  c) != 	4'({12'(f[c +: 2]), PS}); automatic logic [69:0] t2_1 = f0(f ? $signed(k) : /* x */  b -  s3, $unsigned(a)); t2_1[c[1:0] +: 1] =  2'sh1; t2_0 =  {s3}; begin t2_1[65] >>= d; t2_0[2] =  b ? ~^ s3 :  ~&	a; end q2 <= ^ h[8] %  8 ; end
  always @(posedge clk) begin : b3 automatic logic [11:0] t3_0 = (b <=  h ? d ==  f :  9) ===  k[36:32] >> 9; automatic logic [31:0] t3_1 = {s3} >>  (~^ f ^  a); automatic logic [47:0] t3_2 = (b // y + z
  &&  a)
>  s3	||  b; t3_2 <<= byte'(t3_2); begin if (t3_1) begin begin if ($signed(~& k)) begin t3_1 >>>= (d ===  (d	!=  t3_1[31])) <= (b >>  h | s3); t3_1 =  t3_2[5:4] ===   t3_1; end end end end q3 <= {h, 9'(s3), PU}
      +  9'd0 ^~  a ; end
endmodule
