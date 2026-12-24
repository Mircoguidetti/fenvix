module gf1103(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [31:0] q1, output reg [0:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [7:0] x, input [7:0] y); reg signed [8:0] t; t = t; case (c[1:0]) -3: begin t >>= $signed(0) >>  7 ~^  10; casex ({a, b}) 2'bx0: begin t =  y[3] /  3'sd2; begin if (e[7:7] ===  d < 	g<=  ^ c[3:1]) begin t[2:2] =  k *  a /  2^  'h60dfc37e /  3; end end end default: begin t[7:1] =  g[c +: 4] >  g ||  f; begin t |= k; t *= ~^ 17 |  8'b100010; end end endcase end -1: begin t[d[1:0] +: 2] &= ^ d[7:2]; end 2'd2: begin case (d[7:5]) 3'd0: begin begin if (int'(b)) begin t[3:0] =  f; t -= + ((s3[1] >>  h) +  c); end else begin t =  g >>>  1; end end end -2: begin case (c[1:0]) default: begin t += (^ 5'd8 ? k :
       d[d[7:5]] %  1) /  8; t[3:0] =  $unsigned((s3 ? 'h2 :  c)
-  y); end 7: begin t =  t5'(e[3:2]) ? t5'(4'(h[12:1])) :  (c[3:2] ? a :
 x[7:7]) >  d <<<  6; end 2'd0: begin t =  {PU, e} >>>  1; t[8:3] =  x; end endcase end 3'd0: begin t >>>= t ^  (t &&  t); t[4:2] =  t[5:1] ===  d ~^  x ? $unsigned(a ? y :  k)	:  y ? h %  2 : // y + z
   d <=  k; end -1: begin case (c[1:0]) -2: begin t[d[1:0] +: 4] =  {d} /  3; t[8:8] =  e; end default: begin t =  ~& y <=  (b
~^  h ===  a); t[c[1:0] +: 4] =  e !=  (c[2:2] ? c :   h[15:4]) ~^ 
$signed(~| f); end endcase end default: begin t =  k ~^  (t ? e[4:4]
:  e); end endcase t[c[1:0] +: 4] =  (a  ===  t >>  0) <<<  0; end default: begin t[6:6] =  k ? k -  d &  c[3:0] :  (a ? a :
       k) === 
h; end endcase t *= (e >=  byte'(4'sh3)) >>  y; t <<= d >=  h !=  d[c[2:0]]; f0 = t; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[d[2:0]][15:0] <= 9'b101010000; if (b) m0[d[2:0]][31:16] <= a; end q0 <= m0[c[2:0]] * d; end
  reg [3:0] r1;
  always @(posedge clk) begin begin begin if (h[10:5]||  c) begin case ({a, b}) -3: begin r1 <=  g <<<  6 &&  c[3:3]; end 3: begin r1[1:0] <=
       $unsigned({k} &&  a); r1 <=   h[c +: 4]; end 3'd4, 3: begin r1 <=  a; end 3: begin r1 <=  ^ (f ||  b) ===  (h ? a :  k); end default: begin r1[3:3] <=  (e ? d &&  /* x */ f : e[d[2:0] +: 3] &  s3) ^~  g[13:3]; r1 <=  f; end endcase end end end q1 <= r1 ; end
  logic signed [0:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else case ({a, b}) 2: begin r2 <=  f; end 4: begin r2 <=  b ? (h !=  a) <<  b :	 e  !=  s3[1]; begin if (e) begin casex (e[1:0] + 1) 4: begin r2 <= ~& c[2] <  (8 &  (g ~^ 
      h)); end 4: begin r2 <=  ($unsigned(f) |  $signed(d[4:4])) !=  ('h4 ? e :  f) >= d *  a; r2 <=  b /  3'sd2; end 2: begin r2 <=  ~& $unsigned(e[4:3] ~^   3); end 3: begin r2 <=  g[s3 +: 1] ~^  k; end default: begin r2 <=  d; end endcase end end end -3: begin r2 <=  c; end default: begin r2 <=  a ? 33'd3590777392 :  r1 >>  7; end endcase
  always @(posedge clk) q2 <= r2;
  reg [0:0] w3; always_comb begin w3 = 32'd645435969 ==  e; begin if ((r2 >  a) /   4'sd5) begin w3 =  ! r1[1] <=  ~& a; end else begin begin if (k[c +: 3] <<<  5 &&  g[13:0] ||   $unsigned($signed(a))) begin w3 =  {7'(3'b1)}; case (e[1:0] + 1) 3: begin w3 = // y + z
   s3[1] <<<  0 <  (a ? s3 :  + r1); end 3: begin w3 =  & (w3 /* x */ >=  /* x */ (w3 ===   5'b10110)); end endcase end else begin begin if (f>>>  1) begin w3 ^= 9'(5 ||  a); w3 =  (a ? 5 &&   g :  h /  2) >  c; end end end end w3 ^= (c
      ^  1'd1 |  h[31:30] <=  e[d[7:5]]) <<  /* x */ 6; end end w3 >>= {w3}; end
  always @(posedge clk) q3 <= w3;
endmodule
