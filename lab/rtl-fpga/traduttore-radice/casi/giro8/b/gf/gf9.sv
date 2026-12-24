module gf9_c0 #(parameter N = 4, parameter signed [5:0] K = -3) (input clk, input signed [32:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = K + y;
endmodule
module gf9_c2 #(parameter N = 8, parameter signed [5:0] K = 5) (input clk, input signed [7:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = x % 5;
endmodule
module gf9_c3 #(parameter N = 1, parameter signed [5:0] K = -14) (input clk, input signed [7:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf9_c4 #(parameter N = 5, parameter signed [5:0] K = -20) (input clk, input [8:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = ~y;
endmodule
module gf9(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [11:0] q0, output reg [31:0] q1, output [6:0] q2, output [27:0] q3, output [15:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [10:0] x, input [7:0] y); reg [8:0] t; t = $unsigned((a&&  x ^~  a) ===  x); begin if (10
      ? s3 // y + z
  <  b |  k :  y ===  (33'sh7c30aff9 ==  c)) begin begin if ({4'(k[c +: 2] %  1), b}
      ? t :  x) begin begin t =
 b inside {8, [4:41]}; end end end end end t[8] *= {11'(y), g}
> 	('1 <=  k <=  (f ^~  d)); begin case (s3) -2: begin t[6:4] *= (b ? d ==  g[d[2:0] +: 3] >  s3 :  c) ||  e[1:1]; t[7] =  h; end 3'd3: begin t[3:2] =
       4'('h0); casex (c)  4'b00?1: begin t =  ~^ (k[29:20] ? x inside {2, [0:69]} :  $unsigned(s3 >>  2)); end 4'b?x?0: begin t[7:7] =  h[30:29] >=  ('h79 <<<  3)	%  4; t <<= ~| 18 |  e; end -1: begin t[6:4] += y inside {6, [5:15]}; end 6: begin t[7:1] += (y[6:5] ? c : /* x */  c) >>>  c[0] // y + z
  <=  ($signed(s3) ~^  e)  ^  y inside {8, [4:44]}; end endcase end 4: begin t[5] =  (t[7:4] |  e ^~ 
y) ^~  h; end 7: begin begin if (~|
      d >>  (+ (~ s3) /* x */ <<<  (t >>>  2))) begin t =  unsigned'(y <<<  g); t =
 ~| e[0]; end else begin t[8:8] =  (4'd2 &&  t[8:2] < 
a) >>>  8 >  x; end end t[7:7] <<= a +  (a ==  (3'd5 ~^  d[6:3])); end default: begin begin if ({b, c}) begin t =
 f[9] !=  ^ (d &&  y) ||  k[a +: 3]; end end begin if ((8 +  $signed({PU, 8'(a), g}))
      %  1) begin t =  (4'shf === 	c[0])
      >>>  7; t &= ~^ (x[d[2:0] +: 1] ? g[d[3:0]] >  {g[13]} :  $signed(5'b1010)); end else begin t <<= {PS} != 	(s3 ? x <=  a ? g[c +: 3]:  {s3, b}
      :  - g); end end end endcase begin t[d[1:0] +: 2] =  (s3[2:2] ? 9'(~& d) :  f[c +: 3] /  1) ? c %  y :  $signed(f *  (f *  t[7])); t += $unsigned(h |  a ~^  f); end end f0 = ~| /* x */ h[a +: 4] ? x[10:3] % 
x[7:1] :
 c -  $unsigned(16); endfunction
  function automatic [7:0] f1(input [3:0] x, input [2:0] y); reg signed [4:0] t; t = f inside {3, [1:21]}; t[3] =  9'd472 &  1'd0; t =  h[27:25]; t =  f >>  8; f1 = a ==  b; endfunction
  gf9_c0 #(19) u0 (.clk(clk), .x((f[12:2]  !=  b inside {8, [4:75]}) <  (c[1]	>> 8 ^~  11) ==  (h	!=  (f  ||  d))), .y({f, PU}), .v(q0[7:0]), .z(q0[11:8]));
  always @(posedge clk) begin : b1 automatic logic signed [6:0] t1_0 = (f inside {8, [3:20]}) <<<  8; automatic logic [3:0] t1_1 = (h ~^  f %  8) +  (k %  7 <  b) >>  2; automatic logic [30:0] t1_2 = e; begin if (~& (b >=  a) ===  (c ~^  (g !=  // y + z
  f)  <<  9)) begin t1_1[1:0] ^= h; end else begin t1_1 =  t1_2 <<<  9; end end t1_2[23:17] =  c != 
      g; case (s3) 2: begin begin if (PS) begin begin if (f1(s3 >  'h3 % 16 >>>  h[s3 +: 4], a)) begin t1_1[1] -= t1_0 %  1 <=  f[11:6]; end end end else begin t1_2 =  a &&  a; begin t1_0 |= $signed({1{PS}}) !=  t1_1 /* x */ -  4; end end end begin t1_1 =  t1_1 *  ~& t1_1; end end 3'd5: begin begin if (b >>>  5) begin casex (c) 4'd15: begin t1_2 >>>= PN; t1_0 <<<= e
&  // y + z
  c[3] -  (signed'(h[25:22]) &&  c[3:3] |  PS); end 4'bx0?1: begin t1_2 <<<= (int'(g ===  f) ? t1_1 :  g[c]) &  (&
t1_1[2] ~^  d[c +: 1]); end default: begin t1_0 =  ^ e ? int'(g ? 32'd1654220951 :
 4'shd) >  h[a +: 3] :  b >  h !=  (t1_1 ||  3'b1) &  (a ? h :  '1); t1_1[1] =  t1_1 >>>  c[2:1]; end endcase t1_1 *= 9'b110001011 ^  f /  5; end end end endcase q1 <= {b, PS, PS} ; end
  gf9_c2 #(.N(3), .K(-8)) u2 (.clk(clk), .x(+ ($signed(a) *  c[c[1:0]])), .y((b ^~  'h0  ? h[0] : // y + z
   c[0:0]) >>  {a, b, PS} /* x */ &  ~ (h -  s3 >>>  0)), .v(q2[2:0]), .z(q2[6:3]));
  gf9_c3 u3 (clk, e[5] ||  '0 <<  7, (b ||  d)^~  $signed(~& d |  d[s3]), q3[7:0], q3[27:8]);
  gf9_c4 u4 (clk, f1({b}, 18), (k /  b >  c[3:0]) <<<  8 ==  f, q4[7:0], q4[15:8]);
endmodule
