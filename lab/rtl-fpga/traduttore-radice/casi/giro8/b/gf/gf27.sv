module gf27(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg signed [31:0] q1, output [0:0] q2, output reg signed [12:0] q3, output reg [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [10:0] x, input [2:0] y); reg [15:0] t; t = (e[7:7] ? $signed(f) :  b) // y + z
  ==  12 ^  f; case (e[1:0] + 1) 0: begin begin if ((h inside {0, [2:28]} &&  h) *  d >>  | c) begin begin if (+ e[d[7:5]] >>>  k[a +: 3] <<< 
      (y ? y :  b) <<  7) begin t[d[1:0] +: 3] =  y ~^  + (k[24:10] // y + z
  <<  5 ||  h); end else begin t += {1{k}} >>> (d inside {7, [0:25]}); end end begin if (y) begin t =  ~ (s3 >=  (x[d[2:0] +: 2] > 
32'sh695429df)); t =  2'sh3 | 	{a, y[1:1]}; end else begin t[c[1:0] +: 3] =  ! (~^  x <<  6) <<  c; t[14] &= (e >  3'b0) /  8'd73; end end end else begin t[c[1:0] +: 4] =  ^ ('h64 +  - (d &  f)); end end begin t[6:3] <<= ~& (|  t[c]); begin if (9'(g >>  6) > 	(c[c[1:0]]===  x)) begin t[14:3] =  ($unsigned(t) >  d[7:5] ? g :  f) -  e; end else begin t |= (a <<<  3 ~^  h) +  | x; t =   {6'(e[5:4]), PU}; end end t[14] <<= $signed(c); end end default: begin begin if ({3{b}}) begin begin t ^= s3[2:1]; t <<= y; end end end end endcase f0 = 1'd1>=  ~| 3'sh6 ? 4'd13 >>  g ^~  /* x */ a *  y ? g ^~  {2'(y), h} :  $unsigned(t[s3 +: 3]) :  a; endfunction
  reg [3:0] m0 [0:7]; always @(posedge clk) begin m0[d[2:0]][1:0] <= (1'd1 ? e[6:4] ===  c[3:3] :  d[d[2:0] +: 4] /  4 ? e[6:3] :  g[8:7]) ? !a ===  a	:  k ^~  e[d[2:0] +: 2] >= 
      d[7:6] >>   7; q0 <= m0[c[2:0]] + e; end
  always @(posedge clk) begin : b1 automatic logic [0:0] t1_0 = a // y + z
  <<  c[2:1]  *  (e ==  20); automatic logic [2:0] t1_1 = $signed(f); begin if (t5'(f0(t1_1 &  s3, g))) begin t1_0 >>>= e ===  e[0] >>  5; end else begin casex ({a, b}) 2'd2: begin begin if (c >  {e, PS}	~^  ~&	(h[22:21] inside {5, [5:58]})) begin t1_0 =  g[14]
      ? $unsigned(d) >>>  0 :  c; end end case (d[7:5]) -3: begin {t1_1, t1_0} <<<= unsigned'(e[5:5]); end -2: begin t1_1[0:0] = /* x */  t1_1; end 4'd15, 1: begin t1_1 =  | k; end -2: begin t1_1 <<= (t1_0 ===  & f) /  4 ? a *  (h <<  7) :  19; t1_0 =  g *  {4{PU}}  !=  (t1_1 ? a :  d[3]) *  c ^~  (h inside {4, [5:27]}) <<<  2; end default ; endcase end 2'b?1: begin t1_1 <<= $unsigned(f0(f0(d	~^  f, ~| t1_0), (f
      || 	16'sh55b0) &&  f0(s3[2:1], d[7]))); t1_0 =  $signed(t1_0 <=   b |  12) *  f0(f <<<  5, e >>>  9); end 2'b1x: begin begin if ($unsigned(g)) begin t1_0 -= $unsigned(- // y + z
  g
      >>  (s3 ==  1'b1 ||  e)); t1_0 = /* x */  d <<<   8 ^~ 	t1_1; end end end 2'bx0: begin begin if (k
>>  f0(s3[1:1] >>  9 <  t1_0 /  g, (t1_0 >>  1) %  2)) begin t1_1 =  {12'($signed((b ? t1_0 :  g[d[3:0]])  >  h)), PS}; t1_1 *= (k ||  + d) <<  2 <<  6; end end end default: begin begin if (t1_0) begin t1_1[0:0] =  ((t1_0 ^  b) ===  f[c +: 2]) // y + z
  <<  3; end else begin t1_1 |= f[2] >  {PU}; t1_0 = // y + z
   c /  ! (h /* x */ ^~  b); end end end endcase t1_1[0] =  a ^~ 
      $signed($unsigned(k))? b |  (b ? s3
      <  11 :  f -  t1_1) :  a; end end t1_1 =   c >>  4
      !=  /* x */ c %  $signed(2'b1); q1 <= d ; end
  wire signed [7:0] w2 = d;
  assign q2 = 11 ===  b &  e;
  logic signed [32:0] w3; always @* begin w3 = (~^ k[31:12] ~^  s3 +  b ^~  8) <  'h42e6cb27; w3[31] =	 $signed(f[4] <=  'h4) ~^ 
(e[7:5]
      ? w2 :  s3[2] ^~  d[6:1]) ==  {b}; w3 += ~^ b; end
  always @(posedge clk) q3 <= w3;
  reg [15:0] r4;
  always @(posedge clk) begin begin if ($unsigned(s3 ||  w3) %  8 <<<  5) begin case (c[1:0]) 3'd0, 3: begin begin if ({h}) begin r4 <=  w3[d[2:0] +: 4] >=  a /* x */ |  -
(w3 <<  0); end end end 3'd0, 2: begin r4[15:8] <=  b ? ~&
d :  ~| // y + z
  (c !=  4'(a)); casez (e[1:0] + 1) 4: begin r4[10:4] <=  'h4ca146d8 ^~ s3 inside {2, [2:34]}; end default: begin r4 <=  'h0; end endcase end endcase end else begin r4 <=  w2 &&   {3'({PU}), s3}; end end q4 <= r4 ^ d; end
endmodule
