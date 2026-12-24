module gf1066_c1 #(parameter N = 9, parameter signed [5:0] K = 18) (input clk, input signed [3:0] x, input [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = x % 5;
endmodule
module gf1066(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output [6:0] q1, output reg [63:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [10:0] x, input [2:0] y); reg signed [15:0] t; t = e[1] ===  (f[a +: 4] ? t[13:9] <  b :  c /  2); t[10:9] =  ~& c +  b ^  h; if (x) return $signed(b); return t; endfunction
  logic [30:0] r0;
  always @(posedge clk) begin begin if (k[19:18]) begin begin if (g) begin case ({a, b}) 3: begin r0[0:0] <=  {2{f[12:9]}}; end default: begin r0 <=  (b ? a :  d) >>  4 >=  (h[30:25] ||  g); r0 <=  (| a ? b:  d /  3'sd2) <  {s3, g}; end endcase begin if (d
<<<  9) begin r0 <=	 f0(~& // y + z
  k[a +: 2], 4'd15 ==  f |  (16'd28411 ? f :  s3)); r0 <=  (s3
      <  d ? g :  h) /  // y + z
  5'd9; end else begin r0 <=  e; r0[18:15] <=  {1'(b |  /* x */ s3)}  ||  (d ? 'h594e2e4e  :   1) >  a; end end end else begin begin if (signed'(^ (+ PI))) begin r0 <=
       ((9'd487 <<  4) -  s3) /  3'sd2; end end end end r0 <= /* x */  9'd234; end else begin begin if (~ $signed(c[2:1])) begin begin if (g>>>  4) begin r0 <=  ~| (s3 &  k); end else begin r0 <=  (a !=  a)
      %  5'd9 <=  /* x */ (h <=  $unsigned(b)); end end end end begin if ($unsigned(b) <=  (a >  19) ==  (e <  18) >>>  5) begin begin if (d
*  d ? s3	!=  0 ===  g[13] :  $unsigned(s3 ? f :	 h[g[4:0]])) begin r0 <=   {s3, a, h} ? g[15:14] :  k; r0[2] <=  (5'sh1b >  (b !=  a)) -  a; end end end else begin begin r0 <=  e; r0 <=  s3; end end end end end q0 <= r0 ; end
  wire [3:0] z1; wire [2:0] v1; assign q1 = {z1, v1};
  gf1066_c1 #(.N(3), .K(-8)) u1 (clk, 20'(c) +  (b |  (c[2:0] |  b)), s3, z1, v1);
  reg [31:0] m2 [0:7]; always @(posedge clk) begin m2[s3][15:0] <= ~| 4'(s3[2] <<  3); q2 <= m2[s3] >>> 1; end
  reg [3:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 41; else casex (c[1:0]) default: begin case (d[7:5]) 4'd5, 0: begin case (c[1:0]) default: begin r3 <=  ~ (5'd26 |  a); end 2'd3: begin r3[3:0] <=  s3 ^  b; r3 <=  17
? c >>   1 :  ~ (s3 ? 2'd0 :  33'd5296233746); end 1: begin r3 <=  f; r3 <=  b ==  (d[6] ||  e); end 3'd4, 1: begin r3 <=
 b +  r0 ==  ~& k[14:0]
|  (16'b101011011000101  ? b	:  b) - 	f *  e; r3 <=  {g[s3 +: 3]} ? 6 >  /* x */ r0 + 
      c :  $unsigned(h[g[4:0]]); end 5: begin r3 <=  ~& int'(d <=  s3); r3 <=  'h0 >>>  2; end endcase end 5: begin r3 <=  +	{3{c}}; casex (c) 4'd13: begin r3 <=  a -  s3 <=  s3[1:1]; end 4'b11?x: begin r3 <=  $signed(k) / 	16; r3 <=  r0[14:10] <<<  2; end 4'b1x01: begin r3[1] <=  (h ? f==  b :  s3 ^  h[28:26]) ? k :  e; r3 <=  h ? f :  e <<<  4; end endcase end endcase r3 <=  f	^~   f0(d
? a :  f, k); end 5: begin r3 <=   ~| ((c ? d :  k) ? d / 
      7:  14 >>  1); end 2'd1: begin case (e[1:0] + 1) 0: begin begin if (| $unsigned(d)
&& k <= f) begin r3 <=  d ==  c[3:3] &   {a, PS} *  c; r3 <=  2'd1; end end case (c) default ; 5: begin r3 <=	 ~& {9'(g), d, PU}; r3 <=  a; end endcase end 2: begin r3[1:0] <=  s3; begin if (32'd4277174203) begin r3[3:0] <=  h +  (r0 ? f ? r0 :  c :  s3[2:2] -  b); end end end 3: begin begin r3 <=  ~^ /* x */ ((s3 ? k :  k) /* x */ + 	s3); r3 <=  20 ^   r0[27:22] ? k :	 h; r3 <=  b ^  17
^  (d[7:3]  |  f) +  a; end end 2: begin begin r3 <=  | k ~^  (h |  a &&  d); end end default: begin begin if (b) begin r3 <=  (33'sh174d529e0 -  d) *  ^ s3; end else begin r3[3:3] <=  (4  ? a :  d) -  e ? b :  ^ (16'b11001100110000 << 7); end end end endcase end 2'b10: begin r3 <=  h %  /* x */ 16 &&  & (f +  c); end endcase
  always @(posedge clk) q3 <= r3;
endmodule
