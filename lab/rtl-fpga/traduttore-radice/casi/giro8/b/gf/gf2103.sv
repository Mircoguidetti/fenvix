module gf2103_c3 #(parameter N = 2, parameter signed [5:0] K = -20) (input clk, input signed [8:0] x, input [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = K + y;
endmodule
module gf2103(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [3:0] q1, output reg [12:0] q2, output [18:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [10:0] x, input signed [7:0] y); reg signed [15:0] t; t = 4'(PS) >>  2; case (c) 4'd6: begin case (s3) -1: begin begin if (~ {h[28:27]}) begin t =  (h |  b) /* x */ -  k[a +: 4]; end else begin t[2:0] <<= $signed(k); t[15:13] =  y * 
      ({PS, PS, x} >>>  (a ? s3 :  a)); end end end 4'd2, 3: begin t[15:1] <<<= d[6]; end default ; endcase case (d[7:5]) 4'd12, 1: begin casex (c) 4'b00?0: begin t[8] =  (a %  1 ? c	:  g[10:7] *  b) /  5'd9; end 4'bx???: begin t[9:5] =  ~^ (y - 
- d); t =  byte'(c
      ~^  e[d[7:5]]) ? e :  $unsigned(d); end default: begin t <<<= (a <=   x[1:1] ==  e) %  3'sd2; t[10:6] *= (k[c +: 2] ? e - 
d /* x */ :  t[5:1]) ^~  y; end endcase t[d[1:0] +: 2] =  {c}; end default: begin begin if (a !=  (y ==  9'sh36)) begin t[14] =  s3 &  (~| t |  h[29:27]); end else begin t =
 e |  g[3:1] >>>  4; end end casez (e[1:0] + 1) default ; 1: begin t &= ~& g[d[3:0]] &&  a; end 1: begin t[10:3] =  e; t[6:5] =  6	? b >=  t[7] :  5'd28; end 4: begin t =  ~| 5 // y + z
  >=  s3[2:2]; end endcase end endcase end -2: begin t[15] <<= h; end 5'd7, 2: begin casex (d[7:5]) 3'b0?1: begin t =  16'd34450 <<  2; end 3'd3: begin t -= c >=  k
%  5'd9; case (c[1:0]) 3'd1, 1: begin t ^= f ~^  f ===  a ? f :  '1 ? b
:  2 >=  b; end default: begin t <<= g
      ? t :  {g}; t =  s3 ? a >>  c >  f :
       k ||  c; end endcase end default: begin t =  a /  7 >>>  9 << 
      5; end endcase t =  $signed(b ^~   f === 	e); end -1: begin casex (e[1:0] + 1) 4: begin begin if (c) begin t = /* x */  | (| c ? k |  d :  h); t += t[6:3]; end else begin t =  & 17 &&  a; t[d[1:0] +: 1] <<<= & a; end end t[6] -= int'(k); end default: begin t = h <<  9; t[1] =  e ~^ 
h[24:18]; end endcase end default: begin begin t =  b; t[d[1:0] +: 3] =  k; end end endcase t >>= (h[30:6] <  c) -  (k // y + z
  &  t) ^  {e} >  (s3[1:1]<=  t); t[14:11] =  (f  ~^  k) >=  {x} ^  /* x */ (32'b110111111011101110101110111100? f[d[2:0] +: 4] :
 b) ===  // y + z
  g; if (c ===  ({1{4'(e)}} |  y <<  5'shd)) return $unsigned(x <<<  7); return t; endfunction
  function automatic signed [3:0] f1(input [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = b; t[15:12] =  - 33'shcba8ad2c >  s3 +  PN <<  5; begin if ({5'(e), y, t}) begin begin if (a) begin begin t += d[6] <= 	9'(t[14:14] <<<  b); t[7] ^= $unsigned(a ? x[1:1] /* x */ :  g); t[0] =  (x /  7 ===  g // y + z
  +  a) <<<  t; end end else begin t =  b; end end end else begin t =  ((a &&  f) >=  + x[2]) >>  /* x */ 1; case (c) 5'd29, 3: begin t[15:7] =  h <=  y[2:2]; t[15:9] <<= b &  f; end 7: begin t =  f <=  (f[s3 +: 3]  ==  a); end default ; endcase end end if ({y[1:0], b, t} ==  y *  s3[1:0]) return f[s3 +: 4] /  5 /  // y + z
  3'sd2; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [0:0] t0_0 = ! h[c +: 3]; t0_0 =  c <  4'(c[3]) ===  c >> 
9; t0_0 =  f0(k[27:4], f0(d, k)) % 
      3'sd2; q0 <= $unsigned(t0_0 ? k[27] :  d) ; end
  always @(posedge clk) begin : b1 automatic logic signed [32:0] t1_0 = (e <  g) <<  (PS  |  b) ~^  b; begin if (c) begin t1_0 += & {g, s3, g}; end end begin t1_0 <<= e[2] < 
e[2]; casex (s3) 3'd5: begin begin if (c) begin t1_0 =  {b, 5'(f0(10, '1))} |  e[s3] >>>  3; t1_0[4] =  7 ^~  | b; end else begin t1_0[29:29] = // y + z
   PU <=  ~ f[7]; end end end 3'd2: begin begin if (f *  h ? h ? t1_0 :  a *  e :  (b ? t1_0[22:5] /* x */ :  k)
>>>  // y + z
  4) begin t1_0[30:26] =  {t1_0}; end end t1_0 =  ~| s3 <<<  (f >  b ^~  f	==  g[c]); end default ; endcase t1_0 <<<= k[31:31] && 	{2'(9), h[17]} &&  // y + z
  (3'd5	<  g ||  'h4); end begin if ($signed(s3) <<  1 ~^  f0(f[9:9], 1'd1 +  b)) begin t1_0[18:18] =  unsigned'($signed(b // y + z
  ===  e)); end else begin t1_0[d[1:0] +: 3] += 4'd4; begin if ({6'(s3), PU} ? d :  ~^ f[11:11]) begin t1_0 =   a -  '0 +  (d /* x */ ? + g :  d -  e); begin t1_0 <<<= $signed(11); t1_0 =  s3 <=  t1_0[26:11]
      ^  g; t1_0[26:25] =  g; end end else begin begin if ($unsigned(h) -  PU *  PU ? a :  k) begin t1_0 =  {PS}; t1_0 =  d *  (a >=  s3); end else begin t1_0 =  ^ (! // y + z
  b <  k[36:20]); end end begin if ($signed(s3 -  (s3 ~^ 	4'sh8))) begin t1_0[22:16] =  (s3 ^  f) >=  (d ? f :  c); end end end end end end q1 <= + h ; end
  logic signed [11:0] r2;
  always @(posedge clk) begin casez ({a, b}) 2'b?0: begin r2[10:2] <=  ~ ({1{PU}} >=  h); case (c[1:0]) 3'd7, 3: begin r2 <=  d >=  b; begin if (- d) begin r2 <=  g; end end end default: begin begin if (~&(f >>  c) // y + z
  -  (~& g > 
      (a <=  '0))) begin r2[11:3] <=
       g[a +: 1] <=  2; r2[9:8] <=  ~ (~| 16'shaf26); end else begin r2 <=  ((a ~^  b) <=  (s3	~^  a)) >>  1; end end end endcase end endcase q2 <= r2 + 1; end
  wire [15:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf2103_c3 #(10) u3 (clk, ~& g <  b, ^ r2 ? g[c] :  + (c===  e), z3, v3);
endmodule
