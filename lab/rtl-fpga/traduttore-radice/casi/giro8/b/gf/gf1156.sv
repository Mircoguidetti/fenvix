module gf1156_c2 #(parameter N = 7, parameter signed [5:0] K = 18) (input clk, input signed [7:0] x, input [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = y - x;
endmodule
module gf1156(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [32:0] q1, output [6:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input signed [7:0] y); reg [4:0] t; t = k; t &= t; begin begin if (b) begin t =
       {7'(s3)}; end else begin t =  {6'(2), 1'(32'd913827014), y} <  b ? s3 %  5
      :  - (2 %  2); end end end if (k) return (e[7:2] -  16'd5079 >  e) *  (x >>>  g); return t; endfunction
  function automatic [7:0] f1(input [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = a; begin if (c[0]) begin t[4:4] = // y + z
   ^ c ^  (15 <<  2 ^ 	(t&& 	9'sh14)); end end t[1] =  (e |  g ? d[1] :  e %  5'd9) -  (d ||  c >>>  4); t <<<= (s3[0] ? b /* x */ :  c) %  4'sd5 >>  0; f1 = 5 <  (k[c +: 4] >>>  9 ^~  'h72 >=  h[26:3]); endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin m0[s3] <= b *  e ===  c[2:2] /* x */ ? - (d |  h[2:0])  :  $signed(k[d[2:0] +: 1]) ==  k[10]; q0 <= m0[c[2:0]] * d; end
  always @(posedge clk) begin : b1 automatic logic [69:0] t1_0 = a  ^~  a >>  7; automatic shortint t1_1 = s3; automatic logic [69:0] t1_2 = c ==  k; t1_2[16:5] <<= f !=  t1_1[c +: 3] >>>  2; t1_1[7:6] =  ~& d ===  f[4]; q1 <= 14 ~^ 	(16'b1110011111000010 ||  k) ; end
  wire [3:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf1156_c2 #(.N(10), .K(-9)) u2 (.clk(clk), .x(33'd2467983113 == 	(~| d ? 3'sh7 :  h[23:14])), .y({3{PS}}), .v(v2), .z(z2));
  reg [15:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else r3[c[1:0] +: 4] <=  b;
  always @(posedge clk) q3 <= r3;
endmodule
