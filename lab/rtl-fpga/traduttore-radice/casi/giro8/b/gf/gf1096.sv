module gf1096(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [12:0] q0, output reg [3:0] q1, output signed [31:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [7:0] x, input signed [7:0] y); reg [15:0] t; t = x |  2'sh0 ||  ~& h >=  (a ^~  s3[0]); t[10:9] =  c >>>  1 || 
(b ? $unsigned(h) :  f[6:5]); t[15:9] =   a ? t[c +: 1]
      ? e :  h[20:1] !=  // y + z
  t[15:15] :  k; f0 = - 5'd9; endfunction
  function automatic [3:0] f1(input signed [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = b *  $unsigned(g[c] %  16); casex (s3) default: begin case (c) -3: begin t[14:3] =  (y +  s3 ? k :  c &&  g) ^  x[2]; t =
 + h >>  7; end 4'd15: begin t[c[1:0] +: 3] =  {g[a +: 3]}; begin t =  $unsigned(b +  k[a +: 2]) ~^  x /  7; end end default: begin t[c[1:0] +: 4] =	 y[6:3]; t[2:0] =  s3 |  b; end endcase casex (d[7:5]) 3'b?01: begin t =  PI +  PU ||  4'('h4); end 0: begin t =  k[36:26]; begin if (g[7:7] <<< 	6 <<<  7) begin t[9] =  {PS}
      ||  a ^~  $unsigned(h); t[4] =  e; end else begin t[d[1:0] +: 1] =  (k[19:1] <<<  1? d
      :  e[c +: 2] ||  g)	+  (k %  7 ? f :  b); t =  ~| (c !=  33'sh1d9859480) ? h :  f; end end end default: begin begin if ($unsigned(d ||  c) ? 33'b10011100101110100100011001000010
:  k / 
      4) begin t =  (y ? t :	 f) ===  1'd1; t[14:9] =  & (s3 ? x :  c) *  t[s3 +: 2]; end else begin t[13:13] |= + (- k); end end end endcase end 2: begin t[14:8] =  x; t =  h; end 3'bx01: begin t[d[1:0] +: 3] =  {9'(g), PS}; end 3'b01x: begin t[c[1:0] +: 3] =  $signed(PU >>  8); end 3'b??0: begin t =  $unsigned(1'b0 /  4'sd5); begin begin t[c[1:0] +: 2] -= !
      g; t &= h[25:5]; t[13:13] =
       h; end begin if (33'd3060459624) begin t <<<= b-  PN >=  g <<<  1; end else begin t[3] ^= ($signed(x) ? b :  a) !=  (int'(a) &   t <<  7); t <<<= ((h ~^ y[4]) +  (a >=  /* x */ d[7:2])) %  8; end end begin if ((t &  $signed(h))
      *  (a >= 
      20'(h))) begin t =  (k[21:6] ~^ 
t) ==  t ? 5'sh1 >>>  e :  $signed(b); end else begin t[7:7] -= ^ b? a :  1'sh1 >>>  9; t =  (t[15] // y + z
  |  g[s3 +: 3]) <<  0; end end end end endcase t *= ! t[12:2]; f1 = (a ? $signed(x) :  y) <  (a !=  (d
      ===  c[3])); endfunction
  wire [7:0] w0 = k[35:3];
  assign q0 = {2{s3}};
  reg [7:0] m1 [0:7]; always @(posedge clk) begin if (w0) m1[g[10:8]] <= (h >>  0 <=  d[7:4]) +  {4{PS}}; q1 <= m1[h[2:0]] * d; end
  wire [35:0] w2 = a;
  assign q2 = a
      ? e[3] ? g :  a :  8'd56 <  g ? w0 :  k;
  bit [5:0] r3;
  always @(posedge clk) begin r3 <=  int'(~ (k[5:4] *  w2)); q3 <= r3 ; end
endmodule
