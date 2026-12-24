module gf1002(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [12:0] q0, output reg [31:0] q1, output reg [3:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [35:0] w0 = (g[a +: 1] >=  a ^~ 
(c[c[1:0]] ? s3 :  s3)) << 	0;
  assign q0 = d[3:2] ||  h;
  always @(negedge clk) q1 <= 5'b0 ~^ 
f |  k ~^  b -  k;
  always @(posedge clk) begin : b2 automatic logic signed [15:0] t2_0 = (c ==  16'd5709 &&  s3[0]) <<<  8; begin if (d <<<  /* x */ h[g[4:0]] &  w0[30:11] ~^   c <<< 	6 >=  (w0 &  w0)) begin case ({a, b}) default: begin t2_0 =  s3; end 4: begin begin t2_0 =  a >  k[11:0] ==  (a ^~ e  &  d); t2_0 =  b; t2_0 |= c[3:0]; end end 5: begin begin if ((5'd27 ? 16 <  5'sh1f :  f) ==  (a ===  ~| g)) begin t2_0 =  w0 ? b :   d[7:7]; end end t2_0 =  e -  // y + z
  s3; end endcase end else begin t2_0 &= {6'(f[11:8])} -  // y + z
  b ===  b; end end t2_0 =  s3 <  (c <=  (s3 ~^ 
      s3)); q2 <= {5'(e)} /  7 <<<  8 ; end
  always @(posedge clk) begin : b3 automatic logic [6:0] t3_0 = $signed(2'sh2); automatic logic [7:0] t3_1 = 4'(! a)  ? d !=  h :  d[1:0]; automatic logic [47:0] t3_2 = d[3] >>  5; t3_2[27:5] =  4 <<   3 ^  a <=  h <  (t3_0 <=  'h5f); t3_1 =  11 ? w0[0] :  {PS, k, 1'(a)} %  /* x */ 7; q3 <= ~^ {e, c} <=  (h[d[2:0] +: 4] ^~  t3_2) ; end
endmodule
