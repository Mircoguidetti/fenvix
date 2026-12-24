module gf2096(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [7:0] q1, output reg [32:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input [2:0] y); reg signed [8:0] t; t = h !=  d; t = 16'd50943 ||  (h[29:24] ||  e[c +: 2]); t |= k[s3 +: 4] >  ! y[2] <  (t[5:3]  ==  d); f0 = {y}
      &&  f[5:2]; endfunction
  bit signed [9:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 1; else begin if (| 8'd253 ^  s3) begin r0 <=	 c &&  h; begin casez ({a, b}) 2'b0?: begin r0 <=  {4{PU}}; r0 <=  c; end default: begin r0 <=
 a |  h[25:18]; r0 <=  c ^~  g[7:6]
      &&  s3 ||  /* x */ {3'(k)}; end endcase r0[d[1:0] +: 3] <=  h  % 
8+ 	| /* x */ (a >=  /* x */ k); end end else begin case (s3) 4'd2, 1: begin case (c) -2: begin r0[9:9] <=  {1{10'(int'(g))}} ? {4{2'(h[1]  ? a :  f[d[2:0] +: 4])}} :  ! a^~  d[7:7] *  17; r0[c[1:0] +: 4] <=  $signed(h[s3 +: 2] ^~  a); end -2: begin r0 <=  b; r0[7] <=  s3 ? f[s3 +: 1] -  g /* x */ >>  9 :  c; end -3: begin r0[7:6] <=  unsigned'(k); end default ; endcase r0[5:4] <=  ~^	k; end 2: begin r0[6:3] <=  ^ h[d[4:0]] >=  (+ h >=  /* x */ e[c[2:0]]); r0[9:5] <=  ~ /* x */ a; end default ; endcase end end
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic logic [7:0] t1_0 = ~|
      (~& 4); automatic logic signed [3:0] t1_1 = h; automatic logic signed [11:0] t1_2 = f /  16; t1_0 <<= ! (h ^  e ? c[2:2] : t1_0); t1_1 &= k ? k[30:6] >=  11 // y + z
  :  5'd9; t1_0 <<<= t5'(19 ==  g ===  14 <  33'sh7d1f04c5); q1 <= {2{t1_2}} >=  t1_2 ; end
  bit [5:0] r2;
  always @(posedge clk) begin r2 <= & c[3:3]; q2 <= r2 ; end
  always @(posedge clk) begin : b3 automatic logic [3:0] t3_0 = h >>  3 >=  k; automatic logic signed [32:0] t3_1 = e[4]; automatic int t3_2 = (a ||  r2) ==  {f[7:1], PU}; begin if ({f[12:8], g, c[2:1]} ==  e) begin t3_1[30:23] &= {9'(& (b ? f :  e)), d}; t3_2 *= $unsigned(t3_0) >>  3; end else begin begin if ($unsigned({t3_1})) begin casex (c) default ; 4'b?x11: begin t3_2 += a; end 4'bx1x1: begin t3_0 =	 ! {f, r2[5:1]}; t3_1 =  g; end endcase begin t3_2 = 4'b1100; t3_0 &= k; t3_1[29] =  g[15:14] >  d &  t3_0[3:3] // y + z
  /  2; end end else begin t3_2 =	 {2{r2}}; t3_0 <<<= b <<<  1; end end begin if (s3 &  f0(r0 |  s3, f *  1)) begin begin if (~^
      $signed(b)) begin t3_0[3:3] =  f; end else begin t3_2 =  4'b101 ? + 9'd224 :  f0(t3_2 +  t3_1, h); t3_1[29:17] -= (b & 
g[d[3:0]] ? a :
       r2 ===  'h564faf89) /  5'd9; end end end end end end begin if (s3[2:2]) begin t3_2[19:9] *= {2{3'(a /* x */ ? e :   t3_2 ? 1'd1	:  t3_2[22:22])}}; end end q3 <= s3 %   7 ; end
endmodule
