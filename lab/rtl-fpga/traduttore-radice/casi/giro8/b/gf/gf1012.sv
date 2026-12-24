module gf1012(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [32:0] q1, output reg [12:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [10:0] x, input [7:0] y); reg signed [4:0] t; t = signed'($signed(+
g)); t >>>= (c >  f) *  4'b1 %  4'sd5; t =  $signed(x
&&  y); begin t[1:1] &= y << 
4; t[0] &= + g; begin if (t ==  {c, e}) begin casez (e[1:0] + 1) 2: begin t =  (c /* x */ /  5'd9 &&  & 11) ^  f; end 4: begin t =	 (x ? {7'(x[9:8]), e} :  c[c[1:0]] ==  b) >  b; t =  'h6f8271c7 <<<  0; end 0: begin t[2:0] <<= & e; end default: begin t =   $signed(s3); end endcase begin t =
       PN; t -= b ? b /* x */ :  {t, k} <<  {y}; end end else begin casex (c[1:0]) default: begin t[0:0] =  {d}; end 2'b01: begin t =  (a <<  9) /  4'sd5; t =  t[4:2]  * 
a
? 5'b10110 :  '0; end 3'd6, 2: begin t =  & d; t |= - (g >>>  7) ===  (y |  f); end 2'b??: begin t =  $signed($unsigned(s3 /  2)); t =  int'(c <<<  // y + z
  0); end 2'b01: begin t =  f; end endcase end end end if ($unsigned(d) %  5) return 20'(k) // y + z
  <<<  ^ x // y + z
  |  y <=  10 - 
      f[2:2]; return t; endfunction
  function automatic [7:0] f1(input signed [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = x; begin if (g[6] ||  g ||  $unsigned(c)) begin t[11:0] ^= 1'sh0 ^~  a; case (d[7:5]) 6: begin begin if (('1 ? a :  a)
~^  !
      h *  a) begin t =
       k; end else begin t =  {2{b}}; end end end 1: begin begin if (g) begin t =  k; t =   d; end else begin t[1:1] =  ~ (a -  f) |  g; t =  f // y + z
  >> 	8 <  d; end end t[15:11] =  PI % 
5'd9 +  (x >=  a >>  4); end -2: begin t >>= (17 &   t) /  2 !=  (g[s3 +: 2] ? d[3:1] >=  x // y + z
  :  'h1d); case ({a, b}) 3'd1, 3: begin t =  a /  2; end 3'd1, 0: begin t[15:9] += $signed(a <<  3 <  h[c +: 3]); end default: begin t[10] = // y + z
   y[c[2:0]]; end endcase end endcase end else begin begin if (PU) begin t =  $unsigned((y
      &&  33'd4922117133) <= 	s3 <<<  /* x */ k); end end end end f1 = b >>>  0 ^~  $signed(s3) ? ~& x ? 4 :  'h4e4efefe *  c[3:1] :  (h[15:6] ? g :  x) <=  g; endfunction
  reg signed [3:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else r0 <=  $unsigned(b);
  always @(posedge clk) q0 <= r0;
  always @(negedge clk) q1 <= c[c[1:0]] ===  b  ? a :  5'd24;
  reg signed [47:0] r2 = 0;
  always @(posedge clk) begin case (d[7:5]) default: begin begin r2[47] <=  d >  h; r2[9:0] <=  (32'sh16be131d |  a) %  5'd9	!=  (& 8 || {d, 10'(f), c}); begin r2 <=  b <<< 	0 ~^  ~& h; r2 <=  ^ (h==  b); r2 <=  f0(h ? r0[3:3] <=  a :  h[26], {1{f}}); end end begin if (h) begin r2 <=  r0[3:1] ^ 
{PS, PS}; end else begin r2 <=  d[7:1]; end end end 4'd4, 2: begin begin if ((h[a +: 2] &&  d ||  16'b1110001011011111) >  s3) begin r2[24] <=
 (~| h |  k) /* x */ ~^  a; end end r2[38] <=  ((b ? '1 :  g) ? a :  h +  f[c +: 4]) <<  9'(e[6:5]); end -2: begin r2[c[1:0] +: 2] <=  33'sh9b248f75 %  5'd9; begin if ({r0, 12'(k ? r0 :  e), PU}) begin case (s3) 3'd3: begin r2[27:25] <=  ~^ /* x */ b -  PN; end endcase end end end endcase q2 <= r2 ^ d; end
  logic signed [7:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 1; else casez (s3) 3'b100: begin r3 <= // y + z
   a&&  b; end 3'b010: begin r3 <=  ({8'(s3[1:0]), c, PS} ? f1(c[3:3], f) :  f[s3 +: 1]) >=  c; end 3'b1?1: begin r3[c[1:0] +: 1] <=  k[5] ? - h[17:14]
      :  h &  r2; r3 <=  ~ (- g); end default: begin r3[1] <=  f <=  '1
~^  s3 <  ! f; r3 <=  ~ e; end endcase
  always @(posedge clk) q3 <= r3;
endmodule
