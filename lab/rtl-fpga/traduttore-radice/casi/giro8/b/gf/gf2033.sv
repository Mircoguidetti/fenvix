module gf2033(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [7:0] q1, output reg signed [12:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [8:0] t; t = ~&{3'(k <  1'sh0)}; t =  c >>>  33'd3642517169 |  f; begin if ((c ? b :  k) ? d ^~  4'b111 /* x */ :  d > 2'd1 ? b &  k :  3'sh6) begin begin if ((& e[a +: 1] ~^ 	$signed(b))==  d[s3] /  3'sd2) begin begin if (20'((x[a +: 2] !=   e) +  x[a +: 2])) begin t =  ~| t +  ! 5'd25 |  t; end else begin t =  signed'(h); t =  - (+ a) <  x; end end begin t |= (f |  e ||  f) ^  4'(h) ===  h; t += (b
      ^~  k) <<  8; end end end end else begin t =  ~
      y; t >>>= d +  s3[1:1] || 
h ? k ~^  32'sha65d48be |  a :  b; end end t =
       f ^~  s3; if ((s3 &&  a) // y + z
  *  (f[c +: 4] | g[13:12])) return $signed(e *  19); return t; endfunction
  function automatic signed [3:0] f1(input signed [7:0] x, input [2:0] y); reg [4:0] t; t = (s3 ^  {b, PS}) >>  s3[2:2] /  7; casez (s3) 3'b10?: begin begin t =  & (PI ? g[8]  :  a); casex ({a, b}) 2'd2: begin t[4:2] =  byte'(y[1:1]); end default: begin t =  ~| a; end endcase end end 3'b??1: begin t[3:1] =  0 *  t5'(d[c[2:0]]); begin begin if ($unsigned($unsigned(g) ~^  x %  4'sd5)) begin t =  {11'(c), 4'(d &&  a), 9'(| (| y))}; end else begin t[3] =  d[d[2:0] +: 2]; t = // y + z
   $signed(1'sh0 ? t :
       b); end end begin if (x) begin t =  (1  >=  (s3 >  b)) +  x; t *= g[11:7] ~^  f ^~  g >>  (e[d[7:5]] >=  e[7:6]); end end end end 3'b??1: begin casez (e[1:0] + 1) default ; 1: begin t[2:2] |= x; t[1:0] =  e ~^  PN +  s3  +  (s3[1:0] +  a); end 1: begin t >>= 12 /* x */ &  h >  t5'(t); t >>>= s3 <<< a? $unsigned(d) :  a >=  h; end 1: begin begin if ((a |  a/  4) /  5) begin t =  2; t =  a // y + z
  <<<  1 ~^  {PU, 12'(y)}; end end end endcase t *= ~| ((s3  ? t[4] :  s3) * 
(x ^~  g)); end default: begin t |= & (~& (! h)); t <<= (b ^  (a &&  PU)) +  (s3[1] &  6); end endcase case (s3) 4'd4, 0: begin begin if (&b) begin t =  y[0]; end end end 7: begin t =
       k; t[4:4] -= y ||  $unsigned(d !=  b); end 4'd15, 3: begin begin if (h ^~  (t[3:3]
&&  18)) begin t[1] = // y + z
   f[d[2:0] +: 4] >>>  9; begin if (y[0:0] &  t[2:2] %  7) begin t[4:3] >>= d[3:0] >>>  4'shb >=  b ? 20'(t) :  d; t &= 6  ||  !
      (& k); end end end end case (s3) -1: begin t = // y + z
   c; t[2:2] =  g[c] <<<  5 <=  g[c +: 3]; end 3: begin begin t += {12'(t), a} <<  7; t =  d[5:4]; t[2] >>= f /  1; end end endcase end default ; endcase f1 = (h	===  g) >>  e[7:1]; endfunction
  reg [31:0] r0;
  always @(posedge clk) begin casez (d[7:5]) 3'b1??: begin casez (e[1:0] + 1) 3: begin casex (s3) 3'b00?: begin r0[8] <=  g; r0 <=  (2'b0 <=  e[4:3]) - k; end 4'd8, 2: begin r0 <=  (b ? b :  g) ===  | 8'sh44 ||  $signed(k); r0 <=  | ((h
      ||  5'd9) | 
      b); end 3'b?x0: begin r0 <=  1'sh1 && 	c; end endcase begin if (a ||  (g[9] ||  e)) begin r0[30:30] <=  h <<  9; r0 <=  k; end end end 2: begin r0 <=  h -  f <<  6
      <<<  2; end default: begin case ({a, b}) default: begin r0 <=  (f &&  f ? a :  2'd1 &&  32'b1001100010111110110000111000101) ? f1(h, e) ? f :  h ==  9'sh1d5 :  $unsigned(f) /  5'd9; r0[31:25] <=	 h ^  16 &  s3; end -2: begin r0[16:12] <= f[d[2:0] +: 1] ^~  h[31:4] && 	{k[13:10]}; r0[15:5] <=  f[3:3]; end 2'd2: begin r0 <=  {a, PU}; end endcase end endcase end default: begin r0 <=  h[c +: 1] >=  (b == b); begin if (h) begin r0 <=  (s3 // y + z
  &&  g) -  a; end end end endcase q0 <= r0 ^ d; end
  reg [7:0] m1 [0:7]; always @(posedge clk) begin m1[d[2:0]][3:0] <= $unsigned({PS, PU}); q1 <= m1[h[2:0]] * d; end
  logic [7:0] w2; always @* begin w2 = g[a +: 3] /* x */ /  4; w2[c[1:0] +: 1] =  ((c ||  g[11:5]) == 	h) >>>  c; w2[2:2] =  '0; end
  always @(posedge clk) q2 <= w2;
  always @(negedge clk) q3 <= b ==  16'sh3bb5;
endmodule
