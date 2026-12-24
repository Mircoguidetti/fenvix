module gf116(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg signed [7:0] q1, output reg [0:0] q2, output reg [32:0] q3, output signed [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [15:0] t; t = s3 /   1; begin if ((g ? h :  x) <<<  9) begin case (d[7:5]) default ; 3: begin begin t[15:14] <<= e <= 
(e ==  g); t |= {1{k}}; end t[7:2] =  $unsigned(f <  b // y + z
  !=  (a !=  b)); end 7: begin t[c[1:0] +: 2] =  a; casex (e[1:0] + 1) 1: begin t =  (~& d ? a ? b :	 b :  'h7fc5ece9) ||   t; t =  b; end default ; endcase end 3'd0: begin t =  ^ (3 -  s3[1:0]); t[c[1:0] +: 3] =  k; end endcase case (s3) 4: begin begin if ({PU, PU}) begin t =  (unsigned'(d) ^  16'shfde0) !=  b; t =  {x, c} ? t :  e; end else begin t >>>= e[7:3] +  t[c +: 3] ==  // y + z
  unsigned'(b); t =  g; end end end 3'd5: begin begin if (k ~^  h[28:22]) begin t =  {3{s3}}; t[d[1:0] +: 3] =  e; end else begin t =  int'(c <  h[30:29]); t -= g[15:12] >=  c[1:1]; end end begin if (c[c[1:0]]
      /  // y + z
  3'sd2) begin t[0] >>= y; t -= (signed'(c) == 
      a)<<  3; end else begin t[c[1:0] +: 1] =  s3 <<   x>  s3 ==  (a /  2
      &  ~& a); t -= s3[2] &  e; end end end 3'd7: begin t = // y + z
   11 ? b >>  $unsigned('h59) :  'h2fc48150 &&  a; end endcase end end t =  ((t[c +: 4] ||  8'shf1) &&  g[d[3:0]]) <<<   0; if (s3) return x; return t; endfunction
  function automatic signed [3:0] f1(input [3:0] x, input signed [7:0] y); reg signed [8:0] t; t = {y}; t =  b +  (y[2:0] <=  k) <<<  9; casex (c[1:0]) 2'd3: begin t >>= (s3 !=  x[1:0]) >>>  4; end 2'b0x: begin t =  {PS, k}=== g[c +: 3] + PS; t[8:1] =  +e &&  t5'(16'sh6712 <=  c); end default: begin t >>= (b ^  (t[3] ? x :  a)) >= 
x *  {k, s3, PS}; begin if ($unsigned(y)) begin begin if (x
? ^ x[1:0] :  e[4:2]) begin t = // y + z
   h[c +: 3] ^~  x; end else begin t =
 c ? t5'(s3) |  e[6:5] :  (f ? x :  c) >>  20; end end end end end endcase begin if ($unsigned(f  >>  k |  g)) begin t[5] =  - (c  <=  s3) !=  f[10:6]; t =  d; end end if ({s3, g} <<  a) return (e ? c :  1) *  s3; return t; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin m0[d[2:0]][15:0] <= int'(signed'(e[0]) ~^  h
      <<< 
9); q0 <= m0[h[2:0]] >>> 1; end
  logic signed [31:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 79; else begin if (h) begin r1[24:22] <=  {PU}; end end
  always @(posedge clk) q1 <= r1;
  always @(negedge clk) q2 <= {3{5'(h)}};
  reg [31:0] m3 [0:7]; always @(posedge clk) begin m3[c[2:0]] <= k; q3 <= m3[h[2:0]] ; end
  wire [35:0] w4 = f[12:12];
  assign q4 = 20'(g)
      &&  (s3 &&  r1)	&  k[24:21];
endmodule
