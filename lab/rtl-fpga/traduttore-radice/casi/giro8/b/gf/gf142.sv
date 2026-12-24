module gf142(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [31:0] q1, output reg [0:0] q2, output reg signed [31:0] q3, output reg [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input signed [7:0] y); reg [4:0] t; t = x *  c; t =  d; begin if (unsigned'(x)) begin begin if (s3 ~^  g) begin t += (y[6:6] ? f
      :  s3)	===  (9'sh96 ? x
:  x) ||  ~| 1'sh1 ===  33'b11100011110110110000001001011111; end else begin begin t =  ^ // y + z
  (e
      +  g ===  {1{d}}); end casez (d[7:5]) default: begin t += k >>>  8 ? 9'(f >>>  9) : // y + z
   c; t =  ~&	(16'b1100110001100 /  8 |  ~& y); end 3'b001: begin t =  e<  ($unsigned(8'sh4d) // y + z
  ? ^ c :  k); end 3'b010: begin t[2:1] =  x /* x */ * 	(x[2] ? 1'sh1 :  3'b101) ===  d *  2'd3; t = /* x */  13 <<<  3; end endcase end end t += x
      ~^  s3 +  {t, PS}; end else begin case (d[7:5]) 4'd5, 0: begin begin if ({8'(0 >>  8), PU}) begin t =  + (y >>>  /* x */ 5 <=  e); t += ~&
(f /  1); end else begin t[2:1] =  y[5:5]; t[2:0] &= {PS, f, k}; end end end 3'd2: begin casez (c) 4'b1?1?: begin t =  (t===  14/  4) <  $signed(d[6]) <<<  6; end 4'b1000: begin t[2:1] <<<= s3; t =  y; end 4'b?110: begin t =  d ==  (e	==  15); end default: begin t =  $signed(b); end endcase t[2] <<<= ! (y <=  b); end -1: begin case (s3) 3: begin t -= d >> d /* x */ /  5'd9 /  7; end default: begin t =  x[3:3]; end endcase end 4'd4, 0: begin casex (c[1:0]) 2'b1?: begin t[0:0] =
 d[3:0] ==  (s3 ? f :  y); end 2'b0x: begin t[1:1] =  20 %  4'sd5 |  (e !=  f ||  t <=  f); end default ; endcase t[4:4] =  h[30:24] ? y :  (y[s3 +: 4] ? 16'd35262	:  5) /* x */ <= 
      t; end default: begin t =  b >  - (s3*  h[31:31]); begin if (~| (d <  h[28:25]) || 
d[6:6] ==  t
<  c[3:0]) begin t =   signed'(e[7:2]); t[3:1] =  f <=  x <<<  k &  (k ? y[7:3] :  5'b1011 !=  2); end else begin t =  (e[7:5] ? s3[1:1] :  h) &&  ^ unsigned'(c); end end end endcase end end case (s3) 2: begin t[4:4] =  x; t[3:1] &= 10; end 4'd6, 3: begin t += - (d +  c); t[3:2] <<= ~^ g[d[3:0]] <  (PI === 
      x[2:2] >> 
      2); end -1: begin casex (e[1:0] + 1) 0: begin t =  d[7:6]; end endcase begin if (+ (~ e[c +: 1])) begin t =  d[c[2:0]]; end else begin begin if ((y[a +: 1] ==  a) -  {PS, 4'(g[d[3:0]])} ~^  {2{9'({f, 3'(d), t[4:3]})}}) begin t &= t ||  1'd0; end else begin t >>>= s3[2:0]; t =  $signed($signed(b)); end end begin if (! b <<<  t[1]) begin t[0:0] =  k[26:10]; end end end end end -3: begin begin case (c[1:0])  3'd7, 0: begin t = /* x */  ^ (a *  c[1] >  (h >=  d)); end endcase t += y; end t =  4'sh9 -  f >>  // y + z
  5; end default: begin t *= t[2:2] ^~  ~^ (d[3] &  c); end endcase if ($unsigned(a)) return ($signed(d) ? $unsigned(d) :  a &  c) <=  {g, 5'('h2c56c7ae), h}; return t; endfunction
  logic [7:0] r0;
  always @(posedge clk) begin begin if (byte'(d)) begin r0 <=  (a ~^  g ? g :  s3) <<< 
2; end else begin r0[7:6] <=  {3{d}}; begin if ({h, k, k}) begin r0[2] <=  (s3 +  a ? 2'd3 :  g[15:5]) /  4'sd5; r0[5:2] <=  a -  b <<<  8 >>>  {e[s3 +: 4]}; end else begin r0 <=  (h[a +: 4] ? a :  '1) >>>  3 ? b :  a; end end end end q0 <= r0 ; end
  reg signed [31:0] w1; always_comb begin w1 = g; w1 =  b ? (h[30:16] ? k[s3 +: 2] :  2) <=  (d >=  '1) :  ~| a; end
  always @(posedge clk) q1 <= w1;
  reg [7:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[c[2:0]][3:0] <= e[7:3]  === 
g[d[2:0] +: 2]; if (b) m2[c[2:0]][7:4] <= $unsigned(w1[18:11] +  a <  (k &&   r0)); end q2 <= m2[c[2:0]] + e; end
  reg [69:0] r3;
  always @(posedge clk) begin r3 <=  c <  h[28:18]; q3 <= r3 ; end
  always @(posedge clk) begin : b4 automatic logic [30:0] t4_0 = (c ? r0 :  r0 ^  9'b101100111) ? r3 ? f >>>  5 :  f -  k[d[2:0] +: 4] :  {k[7:3]}; t4_0 =  h[s3 +: 4] ^~  ($unsigned('1) ? f +  4'shc	:  b); t4_0 ^= ((d[7:7] ? t4_0 :  s3) ? r3[a +: 4] :  h  ===  h) ~^  f[11:2]; q4 <= s3 -  f0(w1[d[4:0]], a) ? k :  r0 ; end
endmodule
