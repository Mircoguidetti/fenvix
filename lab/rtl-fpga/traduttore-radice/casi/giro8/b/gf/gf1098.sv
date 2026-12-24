module gf1098_c1 #(parameter N = 3, parameter signed [5:0] K = -18) (input clk, input signed [7:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf1098(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output [23:0] q1, output reg signed [63:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input signed [2:0] y); reg [15:0] t; t = 14 >=  c; casex (e[1:0] + 1) 4: begin t[15:15] =  9'(~| (t[s3 +: 4]
      *  5)); end 1: begin t >>>= {a}; begin if (k) begin begin t[13] =  s3; t -= g &  d[0] <<  0; end end end end endcase begin if ((g <  s3 ||  (a ? s3 :
 y))
<  e) begin t =  t; t =  x; end else begin t =  k; begin if ((s3[0] ? ~ b :  2'sh2 <<<  c) &&  ! a) begin t[8] = /* x */  y ==  b; end end end end t[d[1:0] +: 3] += ~^ (g[15]  &  PU) <=  (y / 
      7 ? y ~^  y[0] :  a &  // y + z
  4'b110); f0 = (k >>  4) %  5 ===  (s3 &&  f *  d); endfunction
  always @(posedge clk) begin : b0 automatic byte t0_0 = (h >> 
      9) +  a &&  k >>>  5; begin if (b |  $signed(s3)) begin t0_0 *= k -  t0_0 >>>  9 >>>  ^(h[d[4:0]] ==  g[10:3]); end end begin if (((a
&&  d) ~^  k[37:0]) >>>  (s3 !=  k[d[2:0] +: 4] |  e[7:1])) begin begin begin if (e >>  /* x */ 3) begin t0_0 >>= (e <  f[11:5]) -  ({g[d[3:0]], PU} >  k[d[2:0] +: 2]); end end case ({a, b})  2'd1: begin t0_0[6:3] *= d[2] ~^  8'd190 <=  d &  f[12:12]; end 3'd4, 2: begin t0_0 =  ~	a ===  t0_0[s3 +: 4]; t0_0 =  ~| (~& d[7:7]); end endcase end end else begin begin if ((s3 | 
      g? b :  e[3:2]) ===  b) begin begin if ((e ===   g[10:10]) >  f ===  (a
      ^  h[12:3]) %  2) begin t0_0[6] =
       9'd174; end else begin t0_0 =  (s3 ==   c) <  e[1] >=  c; t0_0 =  (b ? +  5'd27 :  &  g)  +  h // y + z
  /  8; end end end end end end begin if ($unsigned(^ 33'sh1080e7743)  >  (h <=  h) - 	(h ? f
:  e)) begin begin begin if (f0(s3 ? b /* x */ :  e, s3) ? a ? d :  {e[0]} :  g) begin t0_0 =  ~ (s3[2:0] &&  c) <  $signed(e[d[2:0] +: 3] ^  h[20:13]); t0_0 &= d >=  s3 ==  t0_0 !=  (k ? g[14:9] :  h); end end case (c[1:0]) default: begin t0_0 &= c; t0_0[2:1] =  e /* x */ |  PN	||  (h >>>  7 ? 9'b101001 :  s3[1:0]); end 3'd2, 2: begin t0_0[1:1] >>= (a ? 2'sh0
      :
 g[c]) ^~ 
(s3 |  b) %  5; t0_0 =  k |  g /  5; end endcase t0_0 =  (c[3:3] ^  2) &  c ~^ 19 *  a %  5; end end else begin t0_0[3:3] *= e >>>  d >>>   7 !=  (f ~^ 1'd0 !=  c); end end t0_0 =  (c[0] ? b +  b :  c[c[1:0]]  ~^  s3) ? t0_0:  h; q0 <= f ||  b ; end
  wire [15:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1098_c1 #(.K(9'd423)) u1 (.clk(clk), .x(h >=  (s3 &&  (1'sh0 &&  k))), .y((3 ? c :  b) &  (e |  f)), .v(v1), .z(z1));
  always @(posedge clk) begin : b2 automatic logic [47:0] t2_0 = $unsigned((16'sh4e42 ? 1	:  s3) -  d); t2_0 =  k; t2_0 *= t2_0 // y + z
  %  4 ||  $signed(k /  4'sd5); case (e[1:0] + 1) 2: begin begin if (e) begin t2_0[d[1:0] +: 1] -= k !=  d; t2_0[8] =  {c, s3}; end end casez ({a, b}) 2'b?1: begin t2_0 =  g; t2_0[29:14] =  b ==  e >= 
(f ^  t2_0); end 5: begin begin if (b // y + z
  &  (d[d[7:5]] ^  $unsigned(c))) begin t2_0[20] *= k[24:8]+  (c ||  f); t2_0 =  $unsigned(unsigned'(~^ c[2:1])); end else begin t2_0 &= k ? {4{1'(f)}} ==  (k ? b :  a) :  d %  5; end end end 2'b11: begin t2_0[23] >>= | (a >>  ~| k); t2_0 ^= int'(c[1:0]); end 2'b?0: begin t2_0[27] =  $unsigned(s3[2:2]); begin if (+ h >=  ~| 9'b10101000) begin t2_0[d[1:0] +: 1] <<= c; t2_0 *= (8'd89 ===  int'(e)) >>>  2; end else begin t2_0 *= (g <<  (f[a +: 3] >=  g)) *  (e >>>  5); end end end default: begin t2_0 =  a ~^  {c, k, t2_0}; t2_0[47:23] <<= (g &  ~| e[d[7:5]]) !=  $signed(| g); end endcase end 3: begin t2_0 =  | ((1'sh1 ? k :  c[c[1:0]]) >= (a ~^  f)); t2_0[30:23] =  (d <=  k[27:10])
      >>  2; end endcase q2 <= (t2_0[23:7] &&  s3) >>>  g[13:13] < 
      + e[7] ; end
  logic [7:0] r3;
  always @(posedge clk) begin r3[7] <= // y + z
   9'd2; q3 <= r3 ; end
endmodule
