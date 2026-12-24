module gf144(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [3:0] q1, output reg [0:0] q2, output reg [3:0] q3, output reg signed [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input [7:0] y); reg [15:0] t; t = x[3] <=  ^  g[10]; t[3:0] =  g ===  ! '0 ===  /* x */ ((h
      ? s3 : // y + z
   x) &&  (16'd59686 ? PS :  g[c])); t |= {c, f, h[20:8]} ==  s3; f0 = y	? b :  y; endfunction
  always @(negedge clk) q0 <= b;
  always @(negedge clk) q1 <= h;
  int r2;
  always @(posedge clk) begin r2 <=  d; q2 <= r2 + 1; end
  always @(negedge clk) q3 <= r2 >>>  0;
  always @(posedge clk) begin : b4 automatic logic signed [47:0] t4_0 = (k < 
      b) %  5'd9; automatic bit signed [9:0] t4_1 = {c, PS} >=  (d <  s3) ? k :  c |  e -  8'd249; automatic logic signed [3:0] t4_2 = k[27:15] ^  // y + z
  s3 <<<  1 <<  2; begin t4_0 =  int'(9) ||  PU; end begin if (e ===  g) begin t4_0[32] =  d ? ^ c ^  t4_0  :  t4_0[30:17] ? d :  r2 > 
      g; end end t4_1 =  - h; q4 <= d[c[2:0]] ; end
endmodule
