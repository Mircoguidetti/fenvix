module gf148(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg signed [63:0] q1, output reg signed [0:0] q2, output reg [7:0] q3, output reg signed [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input [7:0] y); reg signed [8:0] t; t = k ^~  (~^ e[0] && 
f); begin casex (d[7:5]) 4: begin t &= ~^ (3'd7+  /* x */ 8'b1101100); begin if (e ? x :  $signed(g >  f)) begin t[7:7] <<= 'h2 /  5 -  s3[1:1] ? a ? x :	 a :  g ||  k; end else begin t[8:3] =  t5'(k); t[4] >>>= 'h441700f7; end end end 3'b1?1: begin t[7:3] <<= b |  h; end 3'bx0?: begin case (c[1:0]) -3: begin t[7:7] =  (1 |  x) != 
      (c[3:3] /* x */ ===  e[2]); t =  ~ ({t, h, x} |  3'd5 == 
y); end default ; endcase t <<<= {3{PU}}; end 3'bx?x: begin begin if (x[10] ==  t) begin t =  y ? f !=  h[s3 +: 3]	:  f <  e ? ~^
x : // y + z
   t; end else begin t <<<= PI >=  k; end end t =  s3 >>>   '0 /  8 <<<  4; end endcase t =  {e}; t[7:2] =
       & (~& c); end t = 'h492276ea / 
      8 * 
(7 *  ~ h[29:29]); t &= {c, h, b}; if ((x <  t[8:8] ^~  // y + z
  d &  k) &  9'd199) return (e <  k) >>>  4; return t; endfunction
  function automatic signed [7:0] f1(input signed [7:0] x, input signed [7:0] y); reg [8:0] t; t = g /  3'sd2; begin case (c[1:0]) -1: begin t =  {k} >>  9 >  (b &  a); end default ; endcase end t[6] ^= x
>=  (g &  b) // y + z
  *  b; if ((x ===  k ? f ==  s3 :  t
      ^~  k) >>>  5) return g[d[3:0]]; return t; endfunction
  always @(posedge clk) begin : b0 automatic shortint t0_0 = ($unsigned(16'b1000101100100111) ||  a) *  b; t0_0[11] =  f - 
      d[2:2] +  $unsigned(h <=  5); t0_0 >>>= 16'd51060 // y + z
  ^  a /  2 <<<  3; q0 <= 9'shf5 ; end
  logic [0:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1 <=  f;
  always @(posedge clk) q1 <= r1;
  logic signed [69:0] r2;
  always @(posedge clk) begin case ({a, b}) -3: begin r2[53:33] <=  '0 ^~  a *  g; begin if (4'(b
*  (a %  4'sd5))) begin begin r2 <=  & d; end end else begin r2[c[1:0] +: 3] <=  g; case (c) 5'd5, 2: begin r2[c[1:0] +: 4] <=  r1
      ~^  ! (r1 !=  33'sh1753663cc); r2 <= k <<  (~| d[d[2:0] +: 4] ~^  k); end 5'd23, 1: begin r2[69:25] <=  (r1 |  c) ^~  8'b10110111; end 5'd31, 3: begin r2[53] <=
       (e[5:3] // y + z
  |  h <  12) <<< r1; end -3: begin r2 <=  ~^ (e[d[2:0] +: 3] ~^  d); r2 <=  r1 <=  s3 /  16; end default: begin r2 <=  f; r2 <= // y + z
   (b | h) &  (b ||  20 *  10); end endcase end end end 2'd0: begin r2 <=  e &&  s3[1:0]; end 3'd4, 0: begin begin if ('h5921b856 &  (c ^~  h &  16'd43592)) begin r2 <=  33'sh197d47011 >  /* x */ $unsigned(g -  e); begin if (r1 ^  a) begin r2[37] <=   c >  d; r2[54:23] <=  $unsigned($signed(g)) +  18; end else begin r2[56:11] <=  (f &&  r1 ===  5) >>  7; r2 <=  h &&  h -  g; end end end else begin begin if (b >>>  1 ===  (e ==  b) |  s3) begin r2 <=  d; r2[28] <=  g[c] ? ~| (~|  e[3:1]) :  d; end else begin r2 <=  a *  4'(16); end end end end r2 <=  a /  7 >=  $signed(g) ==  h; end default: begin begin if (h |  f) begin r2 <=  {c[3:1], 3'(4'shd)}; case (c) -2: begin r2[65:61] <=   a ? b :  8'b10011110 -  (c ||   d[3:2]); r2[61:50] <=  $unsigned((a ? g : // y + z
   b) %  5'd9); end 4: begin r2[d[1:0] +: 4] <=  (d ? c ? 17 :  k[35:15] :  k /  3)  *  // y + z
  5; end -3: begin r2 <=  s3 &&  (f
||  a); end default: begin r2 <=  ^ (d>  e[6:5]); r2[d[1:0] +: 1] <=  d[6:5] + 	(f &&  a); end endcase end end r2 <= // y + z
   (h ? f1(d, h[31:30]) :  c) &&  e +  8'd216; end endcase q2 <= r2 + 1; end
  always @(negedge clk) q3 <= a / 3'sd2 ? e :  (15  ~^ 
      9'd371)  /  1;
  always @(posedge clk) begin : b4 automatic bit signed [9:0] t4_0 = s3[0] / 16; t4_0 -= ~ s3; begin if (^ (+ 1'd1) <=  0) begin t4_0 =	 d[d[7:5]] <  /* x */ c; end end t4_0[7] += t4_0[8:4] <<  (f /* x */ &&  d[2:0]) <  a; q4 <= s3^  $unsigned(f) <<<  1 ; end
endmodule
