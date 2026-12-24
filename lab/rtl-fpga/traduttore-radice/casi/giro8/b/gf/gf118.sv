module gf118_c3 #(parameter N = 5, parameter signed [5:0] K = 12) (input clk, input [32:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = x % 5;
endmodule
module gf118_c4 #(parameter N = 7, parameter signed [5:0] K = -8) (input clk, input [3:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x * y - N; assign v = ~y;
endmodule
module gf118(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [32:0] q0, output reg [31:0] q1, output reg [32:0] q2, output [11:0] q3, output [6:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [10:0] x, input signed [2:0] y); reg signed [8:0] t; t = 16 +  (a|  - h); begin if (x -  /* x */ (9 <<<  2'b1) %  7) begin casez (c) default ; 4'd8: begin t >>= ((4'd1 ~^  c) >  f %  8) <<<  // y + z
  (a // y + z
  ? s3[1:0] :  33'b11001001010101010001110100001); end 4'b0001: begin begin if ((b ~^  f[8]) !=  | k ~^  ('h4a8b7568 ||  4'shc ==  d)) begin t[0] <<<= 'hb4; t |= 2 +  (a ~^ 
      b) ~^  {8'(x ? f :  10)}; end end end endcase end end f0 = (e[5]  >>  8) *  6  ==  g; endfunction
  function automatic [9:0] f1(input signed [10:0] x, input signed [7:0] y); reg signed [4:0] t; t = g; begin if ((g ||  h[20:16]) !=  (f !=  g) // y + z
  >=  x >>>  7) begin begin if ((g <  s3[2:1] +  b) /* x */ +  (f *  b  >  (h ^  b))) begin t =  c[3:3] >=  t[3:3] != 
(PU &&  a)  !=  (b /  2 ~^  d[7:1]); begin if (x[9:9] +  c[3:0]+  a << 	7) begin t =  $unsigned(b); t >>= &
      k[14:12]  ? ('0 ^ s3) !=  $signed(t) :  d <  ('h74 !=  '0); end end end else begin t =  int'(t); begin t[2] <<= ({PS, k, f} >>  0) % 
8; t[1:1] -= 9'(9'b110001); t[0] =  ~& (8'd17*  h) ===  b; end end end end else begin begin t =  g; t = /* x */  s3[0] <<<  2; case (e[1:0] + 1) 4: begin t =  ~^ e <=  {s3, c[c[1:0]]}; t[4:1] =  (a <  h &&  x) &  - (x >>  6); end 3: begin t =  y[d[2:0] +: 4] ||  h -  + h; end 2: begin t[3:3] = /* x */  x; end 3: begin t[2] ^= x >>>  /* x */ 0; end endcase end end end f1 = {3{PU}}; endfunction
  wire [2:0] w0 = e;
  assign q0 = (h ==  a |  8'sh65) === ('1
      ||  b -  e);
  always @(posedge clk) begin : b1 automatic logic signed [6:0] t1_0 = (f &&  d) >>>  0 ==  ~ (b
      %  5); automatic logic [2:0] t1_1 = g &&  c /* x */ ~^  (c ~^  w0); automatic logic signed [0:0] t1_2 = b; t1_2 =  t1_2 +  f[10] ||  a; t1_2 =  32'sh8e89f829 <  (k ? c :  c[c[1:0]]) +  (g /* x */ <<  d); q1 <= (t1_2 <=  ~ d[4:4]) >>  6 ; end
  always @(negedge clk) q2 <= {1{f[s3 +: 2]}};
  wire [3:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf118_c3 #(.K(5)) u3 (clk, h +  16'b1110111100010010 &&  e -  d ? f : /* x */  k ? b <<<  2 : c, h /  1, z3, v3);
  wire [3:0] z4; wire [2:0] v4; assign q4 = {z4, v4};
  gf118_c4 #(.K(18)) u4 (clk, f[7:7]
      >= 
      s3, {h[30:28], a}, z4, v4);
endmodule
