module gf2076(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output [12:0] q1, output reg [12:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [32:0] r0;
  always @(posedge clk) begin r0[32:23] <=  (! a >>  4) +  (a << 
7 ? g :  c); q0 <= r0 ; end
  wire signed [19:0] w1 = int'(b ||  h[29:0] ? h /* x */ +  5'd22 :  b);
  assign q1 = ((d == 
      1'b1)	>=  s3) %  5'd9;
  always @(posedge clk) begin : b2 automatic byte unsigned t2_0 = 9'(s3[2:2]); begin if (w1) begin begin if ({t2_0[s3], w1[19:16], 10'(k)}) begin t2_0[4] >>>= c[3:2] ? b :  $signed(f||  c); end end end end casex (e[1:0] + 1) 3: begin t2_0[7:3] =  b |  t2_0 >>>  1; end endcase begin if (k /  7) begin begin if ({g, s3}) begin t2_0 =  e ? g && 
a
:  | f; t2_0 += (e ? k? r0:
 s3 :  t2_0[3:3]) ===  + b <=  t2_0; end else begin begin if (13 >= 
      e) begin t2_0 =  $signed(4'd12); t2_0[7] =  (a /* x */ ? 4'd0 :  ~^ 5'b1000)
||  - {h[28:28]}; end end begin t2_0 >>= 9'b101110101; end end end end else begin casex (s3) 3'b1x?: begin t2_0 =  w1; t2_0 >>>= (w1 /  5'd9
      ===  c) *  - (h[12] <<< f); end 3'b?x?: begin begin if (t5'(16'd3481 >>  8)) begin t2_0 =  b; end else begin t2_0 =  g; end end end default ; endcase case (c) default: begin t2_0[2:2] =  & c %   1; t2_0[7:1] =  f ? b :  ~^ (~| e); end -3: begin begin if ($unsigned(- g)) begin t2_0 <<= r0; end end t2_0 >>= (11 %  16 ? w1 :	 5) >=  $unsigned(a); end 4: begin t2_0 = b <  r0[c +: 3] << 
      f >>  b; t2_0 =  e >=  8'd166; end endcase end end q2 <= $signed(t2_0) ; end
  t5 r3;
  always @(posedge clk) begin casex (d[7:5]) 3'bx?1: begin r3 <=  - ('0 <  b) ~^  a; end default: begin r3[2] <=  (h[30] ? a :  w1) /  3 >  (e[c[2:0]] ||  f); end endcase q3 <= r3 ^ d; end
endmodule
