module gf2053(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [12:0] q0, output reg [32:0] q1, output reg signed [7:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [35:0] w0 = ~ h -  ~^	f;
  assign q0 = (d ^~  h ^~  d)
      *  e;
  always @(posedge clk) begin : b1 automatic logic signed [32:0] t1_0 = & (- d) |  d; begin if ((c[c[1:0]] >  c[2:1]) %  8) begin case (s3) -3: begin t1_0 =  ! // y + z
  (f ==  b) %  // y + z
  16; end 4'd14, 3: begin t1_0 =  a; t1_0 =  (d[6]	<< 2) -  t1_0  &  h <  (k? k[34:31]:  k); end 4'd0, 1: begin casex (e[1:0] + 1) 2: begin t1_0 =  {12'(a), PS, 6'(a // y + z
  %  4 >=  w0[d[2:0] +: 2])}; t1_0 -= (t1_0 ~^  w0[11]) +  33'b101000011111110001111001011010111 %  5; end endcase t1_0[c[1:0] +: 3] =  (~^ h >>>  6) -  (w0 <<  g); end default: begin t1_0 =  $unsigned(~ w0[24:12]); end endcase begin t1_0 =  ~ $unsigned(h); end end else begin begin t1_0[c[1:0] +: 3] |= 4'd6; casex (c) -1: begin t1_0 <<<= $signed(t1_0); end -2: begin t1_0 =  {g}; t1_0[30:25] = /* x */  (t1_0[a +: 2] ===  4'b1100 ===  - a) %  7; end -2: begin t1_0 =  | d; t1_0[d[1:0] +: 4] =  e <  (w0 *  a <  h /  // y + z
  3); end 4'b101x: begin t1_0 =  d /* x */ +  c  ? ~^ (g &  a) :  & g[a +: 1]; end default: begin t1_0[d[1:0] +: 3] =  a  ^~  s3[0:0] // y + z
  ||  (b ||  t1_0[19] ? h :  g); t1_0 |= g // y + z
  %  2 ^~  f[11:11]; end endcase t1_0[6:6] >>= c[1:0]; end t1_0[29:1] += a <<<  9 ^   e >> 	9 ^~  g; end end t1_0 =  ~& (4'd3 ^~  s3[2:2])	!= ! a; q1 <= f[9:7] << 	s3 ; end
  shortint r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else r2 <=  b;
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic logic signed [3:0] t3_0 = ! w0[a +: 1]; begin t3_0 =  {10'(~| e[5]), PS}; end begin if (PI  ^  (s3[2:0] <  c |  $unsigned(w0))) begin casez (d[7:5]) 3'b10?: begin t3_0[1:1] =  ^ h[g[4:0]]; end 3'd3: begin begin t3_0 <<= a &&  k >=  (13 <  r2); end end 5: begin begin if (^  r2) begin t3_0 =  (r2 <=  t3_0 ||  e) === 
& 7 %  8; end end end default: begin t3_0[2:0] =  ^ ((a ^  /* x */ c) -  e); t3_0 =  s3[2]; end endcase t3_0[3:3] *= 16'b1000000000100111 /  3'sd2 &  /* x */ e; end else begin t3_0 &= a <  e !=  3'sh6 <<  1; end end q3 <= (g <<  g[d[3:0]] ? a :  f[4:4]) ^ 
      c ; end
endmodule
