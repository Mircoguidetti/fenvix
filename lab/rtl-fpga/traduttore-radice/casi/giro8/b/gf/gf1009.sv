module gf1009(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg [0:0] q1, output reg signed [12:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input signed [2:0] y); reg signed [15:0] t; t = 4 >  // y + z
  x[6:2] ===  t ? f[d[2:0] +: 2] ===  {h, h, h} :  e ^   s3; t[12:11] &= ~^ // y + z
  x /  7 <<  2; t =  y %  5'd9 &&  ^ e[4:2] &&  (~ e &&  PN); t[8:3] =  b !=  (g ===  3'd0); f0 = y; endfunction
  function automatic signed [7:0] f1(input [3:0] x, input signed [2:0] y); reg [8:0] t; t = 0 >  4'd12 ===  t - (c ? c[3:1] // y + z
  :  h); t =  $signed(a ==  h ==   f); case (e[1:0] + 1) 0: begin t[4:0] =  (d <=  k) / 	7; t[c[1:0] +: 2] ^= b <=  x -  d ? 16'd61304 != 
c[0] :  16'd55895 &  $signed(a); end default: begin t[d[1:0] +: 2] *= e[1]<<  c |  f *  $signed(x[2:1]); end endcase f1 = (t >=  f) -  k; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin m0[d[2:0]] <= f ? b ~^  c[c[1:0]] :  (d[7:1] >>>  4) + 
      (s3[2:2] &&  c); q0 <= m0[h[2:0]] + e; end
  bit signed [9:0] r1;
  always @(posedge clk) begin r1[9:8] <= a /  // y + z
  4; q1 <= r1 + 1; end
  always @(posedge clk) begin : b2 automatic shortint t2_0 = h ^~  b <<  k[31:9]; automatic logic signed [31:0] t2_1 = (g ? h :  a) <=  e ==  {PU}; case (s3) 6: begin begin if (t2_0 %  4) begin casez (e[1:0] + 1) 2: begin t2_1 =  f0(t2_1[28:8] /* x */ ? 5'd24 :  32'd2849990828 ^~  a, e[c[2:0]] >=  ~| 7); t2_0[13] =  c ~^  d[3:0] <<<  2 ? 20'(k[d[2:0] +: 3]) ? k &&  r1[c +: 2]  :  a  :  (r1
===  s3)	-  a; end 1: begin t2_1 =  e[4:0] <=  ~ (r1
      || 
b); end 2: begin t2_1 &= ~& (! (PN >  f)); t2_0 &= a ? s3 <  /* x */ a :  3'd2 ? !e :  {a, s3}; end default: begin t2_0 += (t2_1[27:27] >=  t2_1) >>  1; end endcase t2_1[16:13] =  e[c[2:0]] >>> 
7 |  ^ a >=  b; end end end 2: begin casez (s3) 3'b??1: begin t2_1[d[1:0] +: 1] =  r1; end default: begin begin if (| e *   f[d[2:0] +: 2] &&  (a || 
h[g[4:0]])) begin t2_0 =  ~& {r1, PS}; end else begin t2_0[10:4] =  t2_1[30:27] <<  7 /* x */ <  (c |  a &&  r1); end end t2_1[27:8] =  (s3 <<<  // y + z
  t2_1[20:11] >=  b) <<  9; end endcase end default: begin begin if (c // y + z
  <<  0) begin t2_1[26:4] = /* x */  r1 >>>  (f[s3 +: 1] & a) ? e ? h :  d >>  3 :  f0('h24, r1); casex (c[1:0]) 2'b10: begin t2_1[21] =  (3'sh7 >>>  3)*  (1'b0 <<  s3[2:2]) /  4; end 2'b01: begin t2_0 =  g %  3 <  a *  t2_1 /* x */ ===  (k ? d :  h) > 
      h; t2_1 ^= $signed(b) &  a; end 2'b01: begin t2_0 ^= f1(a ? h	:  'h4, f) >= 
(t2_1  >  g	<=  s3[1]); end default: begin t2_1 =  b |  e; t2_0[11:10] =  c /* x */ ? $signed(a)
:  s3 <  t2_1[18:0] ^  h >>>  2; end endcase end end t2_1[6:6] <<<= a -  ! r1 >>>  (a ^~  s3[2:1] |  b); end endcase begin if ($unsigned(h[c +: 2]) // y + z
  + 	k ? g :   e) begin t2_1 >>= 9'(f1(b, c)) |  8'b1010011 <=  a; end else begin t2_1 =  16'b1100101010001001 <<<  2; end end q2 <= (b ? ~ a :  9'd60 ? d :  14) ==  (8^  f[a +: 4]) ; end
  int r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else begin begin if (r1 >>>  c ==  c /  3'sd2 /* x */ ^  a <  {f}) begin begin r3 <=  3 >>>  2 >= ~^ k; end end else begin r3 <=  f0(k, 8'd23) ~^  f0({r1, r1, 12'('h100afb0f)}, 6 // y + z
  >>>  2); end end r3 <= /* x */  h; r3 <=  b /* x */ /  5 %  7; end
  always @(posedge clk) q3 <= r3;
endmodule
