module gf109_c0 #(parameter N = 2, parameter signed [5:0] K = 18) (input clk, input signed [7:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x - K; assign v = ~y;
endmodule
module gf109(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [23:0] q0, output reg [31:0] q1, output reg [7:0] q2, output reg [32:0] q3, output reg [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [3:0] x, input [7:0] y); reg signed [4:0] t; t = (h[30:30] !=  s3 ~^  d -  e)
      ==  (g == s3 |  a); case (d[7:5]) 4'd4, 3: begin begin begin t <<= 1'b0 %  3'sd2; t =	 ! ((g &  f[9:8]) >=  PU); t =  h ===  PU >  t-  a; end t =  h !=  9'shd7; end end 7: begin case (c)  5'd14, 1: begin t[4:4] ^= ~^ (3'd3 &&  h); begin if ((e
==  g) >>  1) begin t[4:3] <<= x; end end end 4'd6: begin t[1] =  - k; end 4: begin begin if (b ===  7) begin t *= ^ h; end end casex (c[1:0]) 2'b0?: begin t =  $signed(b) !=  k; end 2'b?1: begin t[4:3] =  a >>  6 // y + z
  ? + (g >>>  0) :  b /  7 %  2; end 2'b0x: begin t -= 9'('h0) ===  h <<<  4; end 2'b11: begin t =  s3 <<<  5; t[4:3] -= (~^ s3 // y + z
  ^~ 
      (h
      ? f /* x */ :  x)) + 
| f; end default ; endcase end endcase t =  b; end 4'd5, 3: begin t -= ~& (g ? b :  x) ||  +(d[7] ^  a); end default ; endcase f0 = f <<  6; endfunction
  function automatic [7:0] f1(input signed [7:0] x, input [7:0] y); reg [15:0] t; t = 2; t[11] =   x - 
| b; t *= unsigned'(8'b1010000); t[10:10] =  33'sh10e1786bd *  t[d[2:0] +: 2] ? t[d[3:0]] :  c[0:0] -  (a -  c); f1 = ^  $signed(b); endfunction
  wire [3:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf109_c0 u0 (.clk(clk), .x(c), .y(h <  g[8]), .v(v0), .z(z0));
  logic [6:0] r1;
  always @(posedge clk) begin r1 <=
 1; q1 <= r1 ; end
  reg signed [7:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1; else begin if (k >  b) begin r2[4:4] <=  k; r2 <=  & // y + z
  (c ^~  g) ? ^ (r1 <<<  1) :  2'b1; end else begin r2[d[1:0] +: 2] <=  d[7:7] <<<  1; begin if (+ (h %  3)) begin r2[5:1] <=  (g <  'h5 // y + z
  &  ~ g) /* x */ *  (d ~^  a); end else begin r2 <=  r1 ? $unsigned({e[s3]}) :  d; begin if ({PS, a, a}
      <=  (4'(4'd10) ? {PU, d[s3], f} :  - f)) begin r2 <= // y + z
   ~ (+ h <<  f); r2 <=  $signed(g[7]); end else begin r2 <=  ! a ? 12 :  16; end end end end end end
  always @(posedge clk) q2 <= r2;
  byte r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 20; else r3[7:7] <=  (a ^  r2)> 	e  !=  ~^ (h <<<  b);
  always @(posedge clk) q3 <= r3;
  always @(posedge clk) begin : b4 automatic logic [47:0] t4_0 = ('h76104b8b  ~^  h[a +: 3] <<  2) ===  + c; automatic logic [32:0] t4_1 = r2 *  r3 // y + z
  &&  e +  k; case (s3) 5: begin case (e[1:0] + 1) 0: begin t4_1[17:16] =  {2{PU}} &&  a; end endcase end default ; endcase t4_1[12] =  | ((a !=  15) <  (t4_1[20:0] === 
e)); t4_0 =  f0(h, k[35:31]) >  5 >=  (13 /  5 > '0); case (s3) default: begin begin if (4'(e |  {b})) begin t4_1 =  4'(& PN)
>>>  6; end end t4_0 =  $unsigned(t4_0); end 6: begin case (c) -1: begin begin if (d) begin t4_0 >>>= & (|  r2[6:4]) ~^  8'd214; end else begin t4_1 >>>= t4_1  <=  (a ||  c); t4_0 =  $signed(r3[3:3] *  (a ^ 
      2)); end end end default ; endcase t4_0[26] =  f; end 5: begin begin if ((k[38] ~^  a) >=  s3) begin t4_0 &= $unsigned({a, d, k[d[2:0] +: 4]})  ~^  h /  3'sd2; end else begin case (d[7:5]) -3: begin t4_0 =  ~& t4_1 ^~  g; t4_1[7] =  r2[5:3] %  // y + z
  2; end 4: begin t4_1[d[1:0] +: 2] =
       t4_1 /  /* x */ 7; t4_1 =	 $signed(3'd7 &&  g); end endcase casez (c[1:0]) 2'b0?: begin t4_0[28:25] =  ~& s3 - 
      {1{r3}}; end 2'b11: begin t4_0[46:9] =  ~ c; end -1: begin t4_1 = // y + z
   k >>>  2
      <=  (k &  t4_1); end 2'b01: begin t4_1 =  1; t4_1 >>>= $signed(r3[5:5]) %  8 ==  d <<<  a; end default: begin t4_1[30:30] >>= r1; end endcase end end begin if ((2'sh1 +  17 ||  r2[5:0]) /* x */ <<  ((c ? a:  g) ^~  r3)) begin begin if (f) begin t4_1 =  + a; t4_0 <<<= t4_1 |  16'shaacf; end end case (e[1:0] + 1) 1: begin t4_0[33:30] =  ~| {c, 8'(h[26:2]), t4_0} <  h; t4_1 =  r1; end 0: begin t4_0 =  a; t4_0[18] =  $unsigned(f0('0, r2)); end 1: begin t4_0 *= b; t4_0 >>>= (k
      ===  f !=  t4_1[s3 +: 4] -  14) <  g; end 0: begin t4_0[43:33] =  | ((g ^~  b) != 
      r1); end default: begin t4_1[8:5] <<<= t4_1[30:25] || b; end endcase end else begin begin if (f0(k[28], f[c +: 4] >=  (g ^~  r2))) begin t4_1[14] ^= + t4_0; end end end end end endcase q4 <= - t4_0  <   r2 <<<  9 ? (a &&  t4_1)  %  16 : ! (e ^  f) ; end
endmodule
