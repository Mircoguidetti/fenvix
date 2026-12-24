module gf124_c2 #(parameter N = 2, parameter signed [5:0] K = 6) (input clk, input signed [8:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = y >>> 1;
endmodule
module gf124(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg [31:0] q1, output [11:0] q2, output reg [12:0] q3, output reg [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input signed [2:0] y); reg signed [15:0] t; t = | {s3}; t[8:4] =  {s3, x, a}; if (t) return 9'b100000010 &&  s3; return t; endfunction
  always @(negedge clk) q0 <= b;
  reg signed [6:0] w1; always @* begin w1 = 3; begin if ($unsigned(s3 ==  ~^ g)) begin w1 =  {PS, h}; w1[1:1] =  ^ (d[a +: 1] ^  e)	<  k[35:29]; end else begin w1[1:1] =  - '1; end end end
  always @(posedge clk) q1 <= w1;
  wire [3:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf124_c2 u2 (clk, f <  (| a ^~  f[2:0]), (! a >>  /* x */ w1 %  5'd9) *  {3{PS}}, z2, v2);
  always @(negedge clk) q3 <= ~| (('0 ==  w1) %  5'd9);
  logic [32:0] r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= 1; else case (c) -1: begin case (s3) 3'd0: begin r4 <=  a >>  5; end -2: begin r4 <=  h[28:6] +  (a >>  0 ~^  d); begin if (int'(h[26:13]) <<  3) begin r4[d[1:0] +: 1] <=  (d ^~  e[d[2:0] +: 4])  <<<  (s3>>>   (b | b)); end else begin r4 <=  byte'(h ^~  g) %  5; end end end 4: begin r4 <=
       (h[8]
~^ 
k &&  c <<  6) === 	((s3 ? h[s3 +: 2] :  b) ^~  (g[13:12]
      ^  // y + z
  33'b1000011110011111000011001010011)); end -1: begin begin if (a %  4 &  (e ? h : // y + z
   g[c +: 3] ? g :	 s3)) begin r4[11:9] <=  $unsigned(h); r4 <=  ~ s3; end end r4[15:5] <=  {w1}; end default ; endcase end 4'd8: begin r4 <=  c >>>  (b +  d ===  b); r4 <=  f /* x */ ~^  b <=  ~| f[9:9]; end 4'd11: begin case ({a, b}) 2'd0: begin case (c[1:0]) 3'd1, 3: begin r4 <=  & 3'sh6; end 3: begin r4 <=  e; r4 <=  $signed(w1) /  3; end 3'd7, 0: begin r4 <=  b | 
      g; r4 <= (PS ? e :  d[s3]) >>  9; end -1: begin r4 <=  (w1 ? k %   16 :  s3 <<<  3) >>>  6; r4[30:29] <=  a -  (k[38:25] +  b); end default ; endcase casex (e[1:0] + 1) default: begin r4 <=  (g ||  k[12]) >  s3 ==  (a !=  h[21:9]) <  c
-  2'sh2; end 4: begin r4 <=  k; r4[4] <=
       g; end endcase end default: begin begin if (a >=  k[s3 +: 1] ===  16) begin r4[32:29] <=  $signed(d[3:3] >=  19 ||  w1); r4 <=  g[10:9]  &&  - (w1 %  3); end else begin r4 <=  s3[2:1] /* x */ ? 20 / 
3'sd2 ===  15 :  a <  h[25:21]; r4[30] <=  c
<<  g
? {g, e[3], k[36:11]} ? 3'd2 !=  5'd1 :  {e[c +: 4], g} :  (s3 !=  s3) <=  b; end end end endcase end default: begin r4 <=  + 32'sh42ed3ecd; begin r4 <=
       (e ? g :
 d[s3]) <=  w1 %  2 <  (s3 ? e[6:4] :  b) <<  f[a +: 2]; case (s3) 4'd9, 0: begin r4 <=  ! d ===  f << 
      9'd160 ? w1
      ==  k
!=  b :  e[2:2]; end 4'd2, 1: begin r4 <=  & e; end default: begin r4 <=  (& f	? {d} :  d) *  (k >>  k); r4[31] <=  ((k[s3 +: 4] // y + z
  ^  s3)  ===  s3 <<  5)
      /  3'sd2; end endcase end end endcase
  always @(posedge clk) q4 <= r4;
endmodule
