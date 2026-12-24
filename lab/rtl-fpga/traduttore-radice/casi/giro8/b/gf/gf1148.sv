module gf1148(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [7:0] q0, output reg [32:0] q1, output reg signed [32:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input signed [2:0] y); reg signed [15:0] t; t = ((13	&&  s3) >=  a) -  {PU, k}; begin t[15:7] =  d[6] !=  (10 ==  x) -  x; t[c[1:0] +: 3] =  {f} >>  (a ? b :  d /* x */ ^~  y); begin if (14 <  e) begin t =  'h191ce78b; case (c[1:0]) 3'd0, 3: begin t[4] <<= ! $signed(y ? 2'd1 :  k); t[11:2] =  f[4]; end 2'd2: begin t[12:0] =  a; end default: begin t[4] =  (s3[1:0] -  s3 ^  h[0:0]) >>  5; end endcase end else begin case ({a, b}) -3: begin t =  (| b // y + z
  &&  t >  x) +  int'(s3[1:1] >   t); t[13:1] =  {k} ==  (33'sh5646adba +  t) %  5; end 7: begin t =  ~ h !=  & s3 ===  (c ==  PU); t[10] =  k; end 2'd1: begin t =  b
      <  s3[2:1]
%  4; t[10] >>>= a; end 2'd0: begin t =  (~ h	~^  a)  <=  ! 5'b1011 /  3'sd2; end default ; endcase end end end t >>= {4{2'(9'sh10c)}}; f0 = ~
('h6 ^  f) /  1; endfunction
  function automatic signed [9:0] f1(input [10:0] x, input [2:0] y); reg signed [15:0] t; t = d /* x */ >>  g[c +: 3] >=  8'shcf >>> 	5; t =  f; f1 = $unsigned(x ==   (g[12:10] ^~  t[d[3:0]])); endfunction
  wire [19:0] w0 = & (| 12) >>>  // y + z
  b+ 
e;
  assign q0 = {2'(s3 &&  3'd3), k, e} <<<  9;
  always @(posedge clk) begin : b1 automatic logic [31:0] t1_0 = a; automatic byte t1_1 = 6 >  e; automatic logic [15:0] t1_2 = (w0 /  4'sd5 >> 
      a) /* x */ - 
(s3 /* x */ -  (d ? e :  g)); t1_0 <<<= $unsigned(- 33'shee0f0b4); t1_0 =  !
      PI; begin if (t1_0 ==  (t1_0[a +: 3] <<  16 ^~  (e ~^  a))) begin t1_0 =  f; end end q1 <= $signed('0) ^~  t1_1 ; end
  reg signed [32:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PS; else casex (e[1:0] + 1) 0: begin case (s3) 3'd0: begin r2[25:18] <=  (f -  9 ? 33'shc5183baa ~^  3 :  f[10:6]) <  (g >>>  c ==  f[a +: 2]); end default ; endcase end 4: begin begin if (b >  $unsigned(f)) begin r2 <=  &2 ^~  (e ~^  b); end end begin if (a) begin casez ({a, b}) 2'b0?: begin r2[d[1:0] +: 4] <=  (g // y + z
  ? + 7 :  s3 <  s3) >>>  7; r2[13:13] <=  w0 <=  ((b ? c[c[1:0]]
      :  b)	|  h); end endcase r2 <=  (a <=  f)/  7; end end end default: begin r2 <=  t5'(& a); r2 <=  signed'(s3 -  32'd3519910139); end endcase
  always @(posedge clk) q2 <= r2;
  reg [31:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[d[2:0]][15:0] <= ! (g ? c :  16'shef47); if (b) m3[d[2:0]][31:16] <= 4'(b >>>  w0) ==  | 15; end q3 <= m3[s3] + e; end
endmodule
