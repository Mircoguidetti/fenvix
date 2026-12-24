module gf1189_c2 #(parameter N = 1, parameter signed [5:0] K = 15) (input clk, input [7:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf1189(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [0:0] q0, output reg [63:0] q1, output [11:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [10:0] x, input [2:0] y); reg signed [8:0] t; t = $unsigned(e !=  x); t[8:5] -= a
/  2 == 32'd3559151307; begin if (h <  t) begin begin t =  ~| 12 // y + z
  ==  (y[2:1] &&  5'b1001) %  1; casez ({a, b}) 2'd3: begin t =  ! d[3:0] %  4'sd5 *  (| h[d[4:0]] ||  g); end 2'b11: begin t += e <<  9; end default: begin t =  ~| ((y ||  k[38:15]) <=  h); t[2:1] |= $unsigned(~| a); end endcase end begin if (k  <=  e <  x) begin casez (c[1:0]) 3'd2, 3: begin t[6:6] =  t	!=  ^ f; end 3'd3, 0: begin t =  {4'(~& (t[8:8] !=  k[s3 +: 1])), h}; t =  {b}; end 3'd2, 3: begin t[8:3] =  b >  /* x */ s3; t -= t5'(s3 &  f); end 2'b01: begin t[4] =  (11 <=  (b |  g)) +  {1'(e), PU, c}; t =  (c[3:2] // y + z
  >=  g[c]) <<<  (y[2:2] ^  y); end default: begin t =  s3 <<  2 // y + z
  ? (c[2] ||  f[d[2:0] +: 2]) |  $signed(t) :  a >  d; t >>>= ^ d &&  6; end endcase begin if ((g[15:1] ~^  b * 
a) <<  1) begin t =  (g >  h |  y) ^~  {9'(d), y}; end else begin t =  (f[d[2:0] +: 3] ==  e)<<  /* x */ 3 ? d !=  x <<  3 :  ~^ (b +  32'd2831929611); t =  s3[2]
      ~^  y <<  4; end end end end end end begin if (a) begin t = /* x */  {PS, PS} ^ 
y; begin if (x <=  {f, a, 8'(~^ t)}) begin t[5] &= - c[3:3]; t[7:7] *= unsigned'(- (~
      g)); end end end end f0 = $unsigned(k); endfunction
  function automatic signed [7:0] f1(input [7:0] x, input [7:0] y); reg [4:0] t; t = !
      (a *  g); case ({a, b}) 3'd5, 3: begin t =  3'd7; end 3: begin t ^= ~| $signed(h); end 2'd2: begin t =  h[c +: 2]; end 3'd4, 1: begin t *= g[d[2:0] +: 2] |  s3; end default: begin case (c) 4'd1: begin begin if (b %  4) begin t =  ((f ||  f) // y + z
  ^  {e[7:7], PS}) >=  {k[16]}; t |= (1'd1 >=  a ? + 8
:  k *  b) ? d /* x */ :  3'sh4 <<  (a <  d[7:1]); end else begin t += e[6:6]; end end end default: begin t += a >>>  1; end endcase end endcase f1 = ~ ((a ? x :
       g) ? x :  3'd2 ||  10); endfunction
  wire [7:0] w0 = 9'($unsigned({3{e[6:5]}}));
  assign q0 = k[s3 +: 3] !=  {s3} <<<  c;
  shortint r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else r1 <=  d[5] >>  s3;
  always @(posedge clk) q1 <= r1;
  wire [3:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1189_c2 u2 (.clk(clk), .x(k[s3 +: 1]), .y({f[9:9], a}
>=  w0), .v(v2), .z(z2));
  always @(posedge clk) begin : b3 automatic logic signed [15:0] t3_0 = 4 >>>  0 <<  b ? d :  h -   5
? e :  d; automatic integer t3_1 = k %  3'sd2 >   (s3 /* x */ >=  s3) ===  c; automatic logic signed [31:0] t3_2 = r1; t3_2[31:31] =  ~& t3_0[c]; t3_0 |= ~^ (d ^~  k[22:13]); begin if (e +  s3 >>  9) begin t3_0[8:8] *= $signed(c ? t3_1[c +: 2]:  r1[15]) <<  0; end else begin t3_1[5] =  ^ // y + z
  f +  (b ~^  PU); end end t3_1[23:16] >>>= (c /  5 ==  '0) > 
(t3_0 <<  1) -  32'd1757957832; q3 <= g ; end
endmodule
