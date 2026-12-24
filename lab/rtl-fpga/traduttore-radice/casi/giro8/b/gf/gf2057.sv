module gf2057_c3 #(parameter N = 1, parameter signed [5:0] K = 7) (input clk, input signed [32:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = ~y;
endmodule
module gf2057(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [31:0] q1, output reg [12:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input signed [7:0] y); reg signed [8:0] t; t = ((e ? t :  t[5:5]) ^~ 	12)  &  (y *  e ^  ~^ d[7:7]); t =  $signed(a); f0 = y /* x */ +  5'd27 ==  (t
+  c &&  d); endfunction
  reg signed [15:0] m0 [0:7]; always @(posedge clk) begin m0[d[2:0]][7:0] <= ~^ h |  (g[13:12] == 	h) -  '0; q0 <= m0[s3] ; end
  logic [47:0] w1; always_comb begin w1 = {c, s3, d}; casez (c) 4'b101?: begin w1 =  & /* x */ (k[c +: 1] ==  b); w1[4:3] =  g[12:4]; end 4'b0?01: begin begin if (c >  f0(k, d
      % 	4'sd5)) begin begin if (a) begin w1[27:14] -= (b <<<  5) +  b; end else begin w1 =  s3[1:1] ===  (a &&  3'd6) ? c :  s3[1:1]; end end w1 =  w1 +  (d /* x */ &&  a) ? f :  s3 ? k : 3'd1; end else begin case (c[1:0]) 2'd1: begin w1 -= f; w1 -= (k /* x */ ? w1[c +: 2] :  9'sh46)  >>  5 >  5; end default: begin w1 =  ('h13615c81 >>  0) +  b; end endcase w1 &= 9'(b); end end w1[26] |= (k ? c <<<  k[a +: 1] : /* x */  k[11:8]) <<  f0(a, s3[1:1]); end -3: begin begin if (a) begin w1 &= 4; begin if (e[4:2] /* x */ ? k %  1 // y + z
  :  16'd64988) begin w1 &= & (c[1] ==  & b); w1 =  ^ b; end else begin w1 =  $signed(c[3:1]) ? {w1, PU} :  k; w1 ^= f0(16'd58109, w1[a +: 1]) <  k /* x */ >> 
4 ^~  (k /* x */ !=  b ||  f <<  a); end end end end w1[40:36] =  (f	<< 
5)	+  h ? c[1:1] <<<  g[d[2:0] +: 3] :  c; end 4'd9: begin casez (s3) 3'b?0?: begin begin if (~^ (^ b /* x */ %  8)) begin w1[13] =  |  (& k[39:39]); w1[32:27] -= 20'(11); end else begin w1[c[1:0] +: 2] = /* x */  ~^ (f[12] +  g) <=  5'shc; end end begin w1[d[1:0] +: 2] -= f; w1[20] =  c[3:0] <<<  4'sh5 // y + z
  /  4 ~^   s3; end end 3'b?00: begin w1 =  b ===  d[6:4] <=  (w1[38:25] &  d[3:2]); end 3'b111: begin begin if (s3[1:0]) begin w1 =  $signed(e ? & w1
      :  16'shc598); end else begin w1[42:0] =  f0(g, w1[22:12]) > 	(d	>  4 &&  // y + z
  '1); end end end default: begin begin if (s3) begin w1 ^= (g[11:4]  <<<  8) -  ^ (h >  k); end end end endcase end default: begin begin if (~^ (k  >>  3)) begin w1 =  f0(c, e) /* x */ *  ($unsigned(k) ? 5'b1010 +  'h2f :  a); begin if (e[a +: 3] <=  b ==  + g) begin w1 -= 2
      %  7 > 	(w1 ? 15 :  e) ? k /  5'd9
      |  /* x */ d :  (4'd6 ? s3 : /* x */  c) // y + z
  ^~  s3; end else begin w1[36:35] *= s3 !=  h; w1 =  ~5'd15; end end end end w1[27:14] = (h[6] ===  c)
      *  (14 &  g); end endcase begin begin if ($unsigned(b)) begin w1 =  (15<<  d ? g
:  a ==  PI) && 	d %  // y + z
  4; end end end end
  always @(posedge clk) q1 <= w1;
  logic signed [32:0] w2; always @* begin w2 = (g |  g[6]) /* x */ >  (a !=  a) |  f[12:12]; begin if (k <=  w2[32:32]) begin w2[15:11] =  (2
      ~^ c[3:0]) <  {g, s3}; end else begin begin if (+
(c >  f[6:6]) || 	e) begin begin w2 =  s3; w2 =   (s3 %  /* x */ 5 ? w2 :  d >>>  g) /  4'sd5; end end else begin w2 =  (f ===  s3) +  (e <=  ~& s3[1]); w2 =  - (w1 *  f) ? 8'd175 :  7; end end begin if (s3) begin begin if (&	(1'd0 ? b ==  w1 :  d  <  h)) begin w2[24] = /* x */  ((b &&  s3)
> 	a >>>  8) /* x */ << 
(w1[38:32] >  /* x */ b // y + z
  &&  a ===  c[c[1:0]]); end else begin w2 =  +
({w2} /  2); w2 =  (b ? f ^  0 :  3'sh5 ^  g) > 
(s3 /* x */ ==  b) * 
      & 2; end end begin w2 = 2'sh3
      /  2; end end else begin w2[c[1:0] +: 2] -= (a &  s3) *  e |  (12 ? a :  5'd26) <<<  h; w2[8] =  ('heb ? k :  b) ^  (e[2:1] ? {1{PU}} :  c[2:2] &&  /* x */ 'h5); end end end end end
  always @(posedge clk) q2 <= w2;
  wire [3:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf2057_c3 #(.K(PI)) u3 (clk, 4'b1111 ^  d[d[2:0] +: 1], $signed(g) >=  s3 ==  (d ^~  6) +  (g |  k), z3, v3);
endmodule
