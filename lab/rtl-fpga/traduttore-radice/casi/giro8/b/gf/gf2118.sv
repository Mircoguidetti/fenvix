module gf2118_c2 #(parameter N = 1, parameter signed [5:0] K = -4) (input clk, input signed [32:0] x, input [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = x % 5;
endmodule
module gf2118(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [63:0] q1, output [23:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [3:0] x, input signed [2:0] y); reg [15:0] t; t = {PS}; begin begin if (~^ (20	-  y <=  h[29])) begin t = // y + z
   $signed(f) <<  5 ? $signed(16 | 
f[8:8]) :   {1{k}}; end end end t[d[1:0] +: 2] |= '1 ~^ 	{3{PS}}; begin if ((17 ? ~^ g[a +: 3]
:  int'(b)) ^~  a) begin case (e[1:0] + 1) 3: begin t -= (a <  k[c +: 1])
      *  b >>  /* x */ 3; casex (s3) -2: begin t =  (s3 <=  (b ^  a)) <<<  7; t = h
      +  (a +  h) >=  ~& t; end default: begin t[15:15] *= k ? h :  e
>>  9; t =   c ==  a &  5'd15 >=  h[s3 +: 2] ^~  (a ||  d); end endcase end 0: begin t[2] |= t; begin if ({k, 12'(d >>  d >>>   5), PU}) begin t =  t; t =   signed'(x[3:0] >  k[39:39]); end else begin t[d[1:0] +: 2] =  s3 ==  d; end end end default: begin t =	 s3; case ({a, b}) 3'd2, 2: begin t =  b %  16; end 3'd0, 1: begin t[11] =
 $signed((k <=  h) - 
      f); t =  e ||  h -  a; end -1: begin t[15:14] =  ('h1 ? g ? a : // y + z
   y[2:0] /* x */ : a) <<<  7; t =  4'(t|  /* x */ g) &&  t <  (s3? s3 :  x); end 2'd0: begin t =  g	==  e; end default: begin t[14] =  (t[d[3:0]] ? g +  d :  a) ==   h[17]; end endcase end endcase end else begin casex (c) 4'b?110: begin t <<= g >>>  1 ^  g[14:14]; t =  3'sh5 ? byte'(h ? k :  PU) :  e >  9'(9'd4); end default: begin begin if (y // y + z
  <<  9) begin t =  (k !=  ! c) /  5; t[8:8] &= b; end end begin if (6 ^~  ~ e ? b  <=  (a ? c :  g) :	 'h7) begin t[13:10] =  y <= f; t =  {d}; end end end endcase begin if (a ? g // y + z
  :  b ^   (h ? PN :  5'd21)) begin t = 0 ^~  s3 ~^  33'd5938953811 /* x */ <<<  s3 ^~  x ===  t[d[3:0]] ==  (b |  9'd486); end end end end if (t ~^  s3 >>>  3 ~^  (y ? y :  PI)) return {PU, 12'(4'b10 ~^  g), f[12:7]}; return t; endfunction
  always @(negedge clk) q0 <= 'h4;
  reg [15:0] w1; always_comb begin w1 = t5'(e); w1 =  ~| f; w1[12] =  '1; end
  always @(posedge clk) q1 <= w1;
  wire [15:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf2118_c2 #(.N(9), .K(-1)) u2 (clk, {h[9:8], s3, s3}, f, z2, v2);
  always @(posedge clk) begin : b3 automatic logic [47:0] t3_0 = b %   7 !=  k; automatic logic [0:0] t3_1 = ((s3[2:1] ? 2'd2 :   b) &&  b |  k) *  'h1; t3_0 =  {s3, t3_0, s3}; t3_1 =  $unsigned(w1); begin if (c[0:0]) begin case (c) 5'd11, 1: begin t3_0 =  t5'(t3_0); begin if (t3_1 <  (a >=  f[11:11]) ~^  (s3 >=  c) <<< 
      2) begin t3_1 =  (1'b0 ? d :	 w1) /  3; end else begin t3_0[d[1:0] +: 1] =  {2'($signed(f)), s3[0:0]}; end end end -2: begin begin if (t5'(w1  |  11)) begin t3_0 <<= 7; end end end 4'd6: begin t3_1 += (g  ? a
:  e) &&  t3_1 <<<  3; end 4'd2: begin t3_1 =  h[20:7]; case (c) 4: begin t3_0 <<<= s3 %  // y + z
  5; t3_1 >>= t3_0 /* x */ ^~  t3_0 >>>  9; end 4'd10: begin t3_0[18:3] += $unsigned(4); end 5: begin t3_0 =  b ^~ $unsigned(c[0]); t3_0[39:36] *= | t3_1; end default: begin t3_1 >>>= w1 <  (w1[c +: 2] /* x */ !=  e); end endcase end default: begin begin t3_0 =  $unsigned(t3_1 /   4'sd5); t3_0 =  t3_1 ==  s3 ? h :  a; end case (d[7:5]) default: begin t3_1 =  g <  4'b1001 &  (g ||  w1[c] ? e[c[2:0]] <<  e :
 d /* x */ >  d); t3_0 =  (k |   h[23]) ^~ 
      t3_1 >>>  0; end -2: begin t3_0[40:3] =  t3_1 >>  9 >>>  2; t3_0 =
       {6'(t3_1 /  1 ? f[4] : h <<  w1), PU, b}; end 4'd8, 0: begin t3_1 =  e ^  w1 |  d ^  b; t3_1 =  {g[8], PU} *  (5'shc ===  0) ^~  (t3_0
      |  f); end 3'd0: begin t3_1 =	 w1; end endcase end endcase end else begin t3_1 -= t3_0; t3_1 &= w1 ^  t3_1; end end q3 <= g[9:7] !=  w1 ; end
endmodule
