module gf2088_c3 #(parameter N = 3, parameter signed [5:0] K = -5) (input clk, input [8:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x - K; assign v = K + y;
endmodule
module gf2088(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [0:0] q1, output reg [0:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = {PU, a}; automatic logic signed [3:0] t0_1 = s3 >  h[c +: 2]; automatic int t0_2 = a >  // y + z
  e ~^  b &  d; casex (s3) 3'b0?1: begin t0_2 >>= signed'(g ^~   g) /* x */ ===  a; begin if ({a}) begin t0_1[3] =  - ((e ==  /* x */ b) >  t0_1); end else begin begin if (PU %  4 << 
({t0_2[19:6], PS, PS} ^~  (d[7:4] ? a :  g))) begin t0_2[30:18] =  (d ? e <  t0_2 :  - // y + z
  t0_2[d[2:0] +: 1]) ^~  (e ^  t0_1[3:3]); t0_0 *= (a ^  {PS, a}) >=  b; end end end end end default: begin begin begin if ({PU, 11'(b), b}) begin t0_1 =  {3{g}}; t0_2[23:17] =  k[25:0]; end else begin t0_2 >>>= $signed(& (e %  1)); end end end t0_0 |= ~| (3'd7 - a) -  ((4'd6 ===  t0_1[0:0]) >=  9'd265 /* x */ *  32'sh7172ab65); end endcase begin t0_0 = // y + z
   ~^ (s3[2] <<  c[2:2]
<  e); begin begin if (| g ? | t0_0 :  c[2]) begin t0_0 =  | ('h77 ===  d); end else begin t0_2[15:9] =  (t0_2[21:19] ==  t0_1 &&  d[a +: 1]
+  a) !=  (g |  a) -  (16'sh134f &&  1'd1); t0_0[2:2] =  t0_2[d[2:0] +: 2] |   (~ 3'd4 ? 5 :  'h4); end end begin if (e +  3'sh6) begin t0_2 = - g; end end t0_0 |= b ? 9'(a) >>  1 :  b; end case (s3) default ; 0: begin t0_2 ^= ^ ((s3 <<  6) %  3'sd2); end endcase end q0 <= int'(2'd2) &&  c ; end
  logic [69:0] r1 = 0;
  always @(posedge clk) begin begin begin if (h /* x */ >>>  d) begin begin if (k) begin r1 <=  s3 >>>  7; r1 <=  c ? c :  g; end else begin r1[d[1:0] +: 4] <=  4'(| (~& k[13])); end end r1 <=  - ({PS} <<< 
      9); end else begin begin if ($signed(c) >>  g) begin r1 <=  $signed(c) |  c; r1[47] <=  (+ a ^  b  <<  2) %  4'sd5; end end end end r1[41:31] <=  ^	(1'd1 &  b) +  ~& (~& 8'sh31); case (c[1:0]) default: begin r1 <=  c; end 3'd3, 1: begin r1 <=  18; end 3'd4, 0: begin r1 <=  f *  (32'd3716945177 ^  f) >=  (k ~^  a <<  5); end 2'd0: begin casex (c)  4'b?x0x: begin r1[50:33] <= /* x */  a; r1[d[1:0] +: 4] <=  h; end 4'b??1?: begin r1 <=  ~ 5 ^~  '0; end 4'b?1xx: begin r1 <=  c; r1[38:10] <=  'h0; end endcase end 3'd5, 2: begin r1 <=  & (e ~^  k); end endcase end q1 <= r1 + 1; end
  int r2;
  always @(posedge clk) begin begin if (c %  /* x */ 2 ==  e &&  e ^ 
e) begin case (c[1:0]) default ; 3'd6, 3: begin r2[27] <=  9'b111101111 &&  1'sh0 ~^ 	r1; r2 <=  g; end endcase begin if (3) begin begin if (s3%  3'sd2) begin r2 <=  PN === 
g[13:7]; r2 <=  r1; end end case ({a, b}) 2'd2: begin r2[c[1:0] +: 2] <=  (b ==  (k /* x */ ||  3'b0)) *  ((h &&  d) >  c); end -1: begin r2 <=  e ^~  k ~^  int'(16 /  3'sd2); r2[29:20] <=  + h << 2 >=  'hb9; end default: begin r2 <=   ~& (f <<  // y + z
  e) ? a :  ~| {a}; r2 <=  signed'(f[c +: 3] %  4); end endcase end else begin begin if ((d &&   e[2:1] ? g :  {d, PS, c}) |  (18 ===  k) >=  f) begin r2[20:8] <=   byte'(k); end end end end end else begin begin r2 <=  c <=  b // y + z
  /  4'sd5; r2 <=  PI ^~  (f[8:0] ~^  g ^  h[2]); end end end q2 <= r2 ; end
  wire [15:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf2088_c3 #(.N(9), .K(-5)) u3 (.clk(clk), .x(d >> 9 // y + z
  ^~ 
a ? s3 ? b :
       e :  h), .y(33'sh2beb969e *  k *  (d %  2) >>  0), .v(v3), .z(z3));
endmodule
