module gf1091(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg signed [32:0] q1, output reg [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input [2:0] y); reg signed [4:0] t; t = a; casez (c) 4'd14: begin begin if (h) begin begin if (byte'(x) << 
(c[3:2] |  /* x */ 11)) begin t[1] =  f[6:6]; end else begin t += a /  3 +  a; t[2:2] >>= f[c +: 2]; end end begin if ((~| 9'd0 >>  4) %  16) begin t[4:4] =  (+ 9'd448 ? g :  d) <<<  h; end else begin t =
       b; t[3] =  e; end end end else begin t =  {2{7'((d[3:3] == 
32'd982316722) <<<  5)}}; end end t -= (c||   9'sh170) <<  (b >>  6); end 5: begin casez (s3) 3'b0?1: begin t =  {PU}; end 3'b10?: begin begin t[0] =  (~ t ^  g >>>  6) /  3'sd2; end t |= ~ (y !=  c); end endcase end 4'b11?0: begin t =  + {4{PS}}; end default: begin casez (c[1:0]) 2'b0?: begin begin t[4:0] >>= b *  ((t ? d :  8'sh14) *  c); t =  f; end begin if (8'd7 &  {2{x}}) begin t[4:3] =  2'sh2
===  ({PU, 4'(x[6:6]), 12'(s3)} ||  + y[2:2]); end else begin t =  y <<  0; t[1] =  h; end end end 2'b?0: begin begin if (h[21:14]) begin t =  (f ^~  2'd0) <<  b ^  b; t[0] =  (h[28:28] ? b
      :  k[30:27]) ===  ({e[5:4], 2'(y)} ? k // y + z
  :  g %  4); end end end default: begin casez (c[1:0]) 2'b00: begin t[3:1] *= y
? d[d[7:5]] :  x &  '0; t <<= ^	e ==  6 |  ~| (d[5] ~^  t); end 4: begin t[3] =  ~& ((f >>  x[3:3]) +  g); t =  t ? (f ? b :  c) ? s3 >>>  x[c +: 4] :  e :  $unsigned(b); end 2'b?1: begin t =   ~^ e; t &= 7 + 
      b ^  e[d[7:5]] +  k[37:33]; end default: begin t += s3; end endcase casez (c[1:0]) 2'b11: begin t += ('h4 ^~  ^ g) >>  0; end 2'b0?: begin t =	 k[21]
<<  ~x[a +: 3]; t[4] =  (e >>>  7 !=  ('h5 ? 4 :  t))
      /  /* x */ 2; end 1: begin t &= $unsigned(s3[2:2] !=  t) <<  1; end 3'd5, 3: begin t =  {PU, PU} %  4 ||   c // y + z
  >>>  f <<  d[4:3]; t[3:0] =  (d ===  x ? {1{10'(c[2:2])}} :  x[10:8]) -  x; end default ; endcase end endcase end endcase t =  PS; t += (e ? t :  d) <<<  14 ? 2'd3 :  f *  (k	-  PS); f0 = g |  9'(h[11:4])  ==   ('h3f027cab ===  y); endfunction
  reg [15:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[d[2:0]][7:0] <= f0(e[2:1], k) -  ('h0 ===  g); if (b) m0[d[2:0]][15:8] <= {3{a}}; end q0 <= m0[h[2:0]] ; end
  logic signed [30:0] r1;
  always @(posedge clk) begin r1[23] <=  h -  (d +  b<  // y + z
  a); q1 <= r1 ; end
  logic signed [69:0] r2;
  always @(posedge clk) begin begin if (r1 *  ! k) begin begin if (e[d[7:5]]) begin r2 <=  ~ (a ===  33'd8180616637) /  4; end else begin case (e[1:0] + 1) 3: begin r2 <=  ((a ? a :  h) ? ~& h :  e[5] ? d :  f[3:3]) ^   (d[1]
>  g) -  h[19:15]; r2 <=	 (a ? 19 :  r1) ===  f; end 0: begin r2 <=  (a >>>  /* x */ 2) +  c[2:0] ~^  k; r2 <=  (20'(r1) || 
11 &  /* x */ c) &  f; end 0: begin r2 <=  b %  2 >>  9; end default ; endcase r2 <=  | r1 // y + z
  ^~  e[7:5] ||  {f[s3 +: 3], a, PS} ==  g; end end r2 <=  f0(b, k); end end q2 <= r2 ; end
  always @(negedge clk) q3 <= | (+ 2'sh0 ^~  d &  r1);
endmodule
