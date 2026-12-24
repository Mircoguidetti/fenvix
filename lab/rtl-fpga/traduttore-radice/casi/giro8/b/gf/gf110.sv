module gf110_c3 #(parameter N = 6, parameter signed [5:0] K = -1) (input clk, input [8:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y >>> 1;
endmodule
module gf110(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [7:0] q1, output reg [12:0] q2, output [35:0] q3, output reg signed [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [2:0] r0 = 0;
  always @(posedge clk) begin begin if (a ? b ^~  e  ===  // y + z
  '0 :  8'd48 ? e :  c) begin r0 <=  ~  h	<<  // y + z
  d; casex (s3) 3'b100: begin r0 <=  g[3] >  12 <=  (f[5:4] ^ (d[s3] |  g[15:14])); case (s3) 4'd15, 3: begin r0 <=  b +  ({PS, g, d} ||  k[a +: 1] <=  h[d[2:0] +: 2]); r0 <=  f[12:12] %  4; end default: begin r0 <=  k /* x */ <  20'(f) <<  (b !=  g); end endcase end 3'bx00: begin r0 <=  $signed(h -  (a >  d)); end 3'bx10: begin begin r0[1:1] <=  unsigned'(-  s3
      ? k[s3 +: 3] &&   17 :  h); r0[2:0] <=  {b, 10'(h)}; end r0[2] <=  b >>>  1; end default: begin r0[0:0] <= a ^~  $unsigned(33'sh9283415f >>  9); casex (s3)  3'bx?x: begin r0 <=  e <  // y + z
  f ==  c; r0[1] <=  {3{s3}}; end 3'd3: begin r0 <=  ! b *  b; r0[1] <=  g; end 3'b1?x: begin r0 <=  $signed(h[d[4:0]]); end 3'b1?1: begin r0 <=  h ? b :  c <<  9; r0 <= // y + z
   & a >>>  5 | 
(32'b10011010100010011100110110000 ? d  :  k); end endcase end endcase end end q0 <= r0 ^ d; end
  reg signed [47:0] r1;
  always @(posedge clk) begin begin begin if (16'b1011101001110101 &&  r0) begin r1 <= // y + z
   f; r1 <=  (f ==  k ? 9'sh1bb : PU <  f[d[2:0] +: 4]) << 
3; end else begin r1 <=  $signed(h); end end end q1 <= r1 ; end
  logic signed [31:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 99; else r2 <=  '0;
  always @(posedge clk) q2 <= r2;
  wire [15:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf110_c3 #(.N(6), .K(-1)) u3 (.clk(clk), .x(k[36:30] %  3'sd2), .y(1'd0), .v(v3), .z(z3));
  byte w4; always @* begin w4 = 'h715bce1b <=  k; casez (e[1:0] + 1) 0: begin w4 =  d; casez (d[7:5]) 3'b0??: begin casex (s3)  3'b0xx: begin w4[6:2] =  e ? h :   18 <<  2 <<  {w4[6:5]}; w4 =  a
      <<  7; end 3'b?x0: begin w4[6] =  r0
>>>  0; end endcase w4 =  ~| (c ? w4 -  r0 :  1'b0); end default: begin begin if (r1 +  b >>   PN) begin w4 <<<= ~ /* x */ unsigned'(r1[20]) ||  w4 |  $unsigned('h21); end else begin w4 >>>= e	? e <<<  3 :  a; w4 -= w4[7:0]; end end end endcase end 0: begin begin if (t5'(a)) begin w4 =  h !=  (& 16'd54833 ~^  a ===  c); end else begin casex (d[7:5]) 4'd9, 1: begin w4 &= ($unsigned(r1) ? ^ b :  w4) <=  f[c +: 3]; end default: begin w4[3] =   t5'(2'd0 <<<  3) *  (r1	<<  2); end endcase end end end default: begin w4 ^= k[26:20]; end endcase case (s3) 3'd3: begin begin if (e / 
1 ~^  (13 ? a <  33'sh1c0a31ded :  e <<   g)) begin begin w4[7:7] =  w4	== 
t5'(s3) !=  ('h0 ^  d ==  13); w4 *= ~| g; w4 =  d <<<  9 ===  32'sh2528073f <<<  7; end end else begin begin w4 += 4'((r2 +  s3) %  5); end w4[c[1:0] +: 1] &= (e /* x */ ? c
:  f) >  $signed(PU) & a; end end w4 =   b; end 4'd0, 2: begin w4 =  b; end 4'd13, 1: begin begin if (int'(w4) -  s3[2:2]) begin casex (e[1:0] + 1) 2: begin w4 =  c ^~  (f ? 16'd60645 : /* x */  9'b11111010) ===  c; end 1: begin w4[d[1:0] +: 1] =  e; w4 += (h > 
r1[a +: 1]) -  {4{c}}; end default: begin w4[7:6] =  e ===  r2; end endcase end end end endcase end
  always @(posedge clk) q4 <= w4;
endmodule
