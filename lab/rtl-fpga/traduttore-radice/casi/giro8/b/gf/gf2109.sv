module gf2109_c2 #(parameter N = 6, parameter signed [5:0] K = 1) (input clk, input [3:0] x, input [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = y - x;
endmodule
module gf2109(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [12:0] q1, output [27:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input [2:0] y); reg [8:0] t; t = 3'b111 ^~  (c >=  x[a +: 3]) <<< 	(c ^~ k[a +: 3]); begin if (c) begin case (s3) default: begin t[8:2] =  s3 +  g // y + z
  &  'h3b7040fb; case ({a, b}) 2'd0: begin t[d[1:0] +: 4] =  $unsigned(a <<  2); end 2'd1: begin t <<<= 5'sh19 >  {3{9'($unsigned(e))}}; t[8:7] =  s3; end 3'd0, 3: begin t[8:7] |= t; t[7:7] *= (16'sh2ca *  d ? h *  x :  s3) -  f[s3 +: 2]; end default: begin t =  b	~^  4'(5); end endcase end 4'd9, 1: begin t =  (a |  a) <<<  b >  t5'(d[d[2:0] +: 2]); end -2: begin begin if (b) begin t =  (t ^~  d ? 16'b1001010100010010 : $unsigned(e)) + 
      (a ? h <<  8	:  y ? x[5:0] :  x[7]); t <<= $unsigned('h2) +  ((h||  9'b100001100) |  h); end else begin t =  y ? y :  3'b101; end end t[7:7] =  a <<<  (c ? c +  k :  'hbd70c6 ? y :  s3); end endcase end else begin t[0] = /* x */  + $unsigned(3); case (d[7:5]) -2: begin t =  k[33]
      ||  g; end 4'd11, 3: begin begin if ((! 1 >=  (f[11:6] <  s3)) >>>  y) begin t = (b ||  h) *  (~& e <<<  $signed(PS)); t >>>= ~^ d[s3 +: 4]; end else begin t =  f <<  ('h6 |  d[3:1]) ~^  (b // y + z
  ? 10 :
       e) -  (y
>>>  a); t =  signed'(| t[s3 +: 4]); end end end 4'd1, 0: begin t[8] =  (e[6:4]
      !=  e !=  x %  3)
      <  a; end default: begin case (e[1:0] + 1) 1: begin t =  6 ==  ~& (k /* x */ <<<  6); t[3:3] =  s3; end 1: begin t |= (f[10:9] ===  {8'(b)}) %  4'sd5; end 4: begin t =  {3'(9), g, x}; end 0: begin t =  $signed(~& s3) &  k[c +: 1]; end default: begin t =
 signed'(13); t[4:3] |= s3; end endcase end endcase end end f0 = e &  e <<<  1 ~^ e[d[7:5]] <<  0; endfunction
  integer w0; always @* begin w0 = (h ^  'h68) -  (h ^  h) >>>  4; begin if (g) begin begin if (g) begin case ({a, b}) -1: begin w0 =  | 2 <  f[4] &  ~& d[0]; end default: begin w0 =	 s3; end endcase begin w0 =  ~| d[7:6]; w0 =  | (w0 /  4'sd5 ? k[34:27] :  16'sh1500); end end else begin case (e[1:0] + 1) 1: begin w0[c[1:0] +: 3] =  e[5]==  $signed(+
      h[26:23]); end endcase begin if (f |  (k ? d	-  b :  d[6:4])) begin w0[31:22] =  f0(f[10:3], 9'b110010100); end else begin w0 =  (a
? e : /* x */  e) ^~  a >  unsigned'(8'b1101001); end end end end end end begin if (a ? t5'(c) >  // y + z
  {b} :  + h[g[4:0]]) begin w0[d[1:0] +: 1] =
       $unsigned(g[0:0]) ||  (5 ? h :  '1) !=  g[c +: 3]; end else begin begin w0[c[1:0] +: 1] =   PS -  b ? e[s3 +: 2] +  & e :	 k; w0 &= + b; begin if ((b ? a ==  w0 :  14) /* x */ <<  9) begin w0[31:31] =  h /  1; w0 =  e; end end end w0 =  10 <  PU; end end end
  always @(posedge clk) q0 <= w0;
  always @(posedge clk) begin : b1 automatic integer t1_0 = d; automatic logic signed [31:0] t1_1 = f0(s3[2:2], a); automatic logic [31:0] t1_2 = h ==  {s3[2:2]}; t1_0 =  & (a <  e); begin if ({2{PS}}) begin case (e[1:0] + 1) 1: begin begin if (d) begin t1_0[19] =  ~^ (unsigned'(s3) ? a :  e); end else begin t1_0 *= $signed(a); end end end 1: begin t1_0[25] =
 c; end 1: begin t1_0[22] =  + (g &&  g); t1_2 <<<= g ||  (k[33:25] +  a ||  w0); end 1: begin t1_2 =  (b |  e	? e /* x */ :  PS ||  d) *  (t1_1 +  c); end default: begin t1_2 =
 g[15:15] >>  3 <<<  9; case (c)  -1: begin t1_2 &= w0[c +: 3]; end 1: begin t1_1 =  f[8:8] |  c ===  c[3:3]; t1_1 =  b *  (c[2:1] &&  g[7:7] ? s3 <<<   7 :  k); end endcase end endcase end end begin if (w0 ^  k &&  16'd24463 &  16'd35917) begin begin if ({9'(d), PS, t1_1[g[4:0]]}) begin t1_2[d[1:0] +: 1] =  {9'(b)}; begin t1_1 -= & a <<<  8; t1_1 =
       k[29:16] >   f0(w0, e) < 
      ~& (c[3:2] ==  t1_2[0]); end end end casex (c) 4'b?0?0: begin case ({a, b}) -1: begin t1_1[2:2] &= b *  e; end 6: begin t1_1 =
 & (f[d[2:0] +: 1] & 
s3 *  w0[d[4:0]]); t1_1 <<= $unsigned(h); end endcase end 4'b11x1: begin begin if (t1_2 <=  (byte'(h[24:7]) &  (h[d[2:0] +: 2] |  c[1]))) begin t1_2 =  (t1_1 ? 5'd10 :
       t1_0) ==  ~^ w0 &  b -  7 <<<  2; t1_1 =  s3
      ? ~| b
-  w0 :  a; end else begin t1_2 |= $signed(4'(3'd0)); t1_1[d[1:0] +: 4] &= {3'($unsigned(b)), 6'(h[28:11] >=  w0[7:4]), PS} ~^ 	& (k[16:16] ? b :  a); end end begin if (~ ((t1_1 || f) |  20 /  7)) begin t1_1 =  w0 | 
16; t1_1 =  g; end else begin t1_2 =  (signed'(s3) ? d[6:5] ==  w0 :  f ? k :  d) <  t1_0; t1_1 =  17; end end end 4'b0110: begin t1_1[c[1:0] +: 1] *= h ||  $signed(c); end default ; endcase end end q1 <= f0(t1_0 >=  e, ~&
(k -  d)) ; end
  wire [7:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf2109_c2 #(.N(7), .K(-4)) u2 (clk, ~& (k ? 8'sh3a :  g |  k), f[12:10] /* x */ <<<  3 ~^  h, z2, v2);
  reg [7:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[d[2:0]][3:0] <= d >>>  /* x */ ((w0[21:0] ^  a) &  f); if (b) m3[d[2:0]][7:4] <= b ==  ~^ s3 >>  a %  16; end q3 <= m3[c[2:0]] ; end
endmodule
