module gf1022(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [32:0] q0, output reg [3:0] q1, output reg [63:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input signed [2:0] y); reg signed [15:0] t; t = ((t ? f :  k[15:12]) &  k) ===  (d >>  7 ===  s3); t[12] =  e[7:7]
-  b ===  32'd925323311; t[d[1:0] +: 1] =  g /  4; t =  $signed(t[15:10] >>>  7); if (2'sh3
      ==  ~ t[3:2] <<  k) return ((f ? c :  a)
      <<  4) *  a; return t; endfunction
  wire [7:0] w0 = ~^ 20'(k) ? k <=  (h[28:18] !=  a) :  c &  (f[a +: 1]	||  f);
  assign q0 = f0(+ (9'sh84 >  f), h);
  logic signed [30:0] r1 = 1;
  always @(posedge clk) begin begin r1 <=  e[7:6]; case (e[1:0] + 1) 4: begin r1 <=  b; end endcase r1[12] <=  ~&
      (- b); end q1 <= r1 + 1; end
  always @(posedge clk) begin : b2 automatic t5 t2_0 = |
f ? ! (k<<  2) : w0 ||  d >  k; automatic logic [2:0] t2_1 = $unsigned(s3< 	f0(f[a +: 4], a)); automatic integer t2_2 = d; t2_0 <<<= f[a +: 1]
/ 	8; case (s3) 2: begin t2_1 =  (g >>  c[3:0] ? w0[7:7] :  {t2_1}) !=  t2_0[3]; end 2: begin t2_1[2:0] =  c; end default: begin begin if (r1 <<  // y + z
  7	>>>  6) begin casez (d[7:5]) 3'b?0?: begin t2_2[26:22] =  t2_1[1:1]
^  ~& g; t2_0[0:0] =  k; end 3'b1?0: begin t2_1 ^= ({PU, e, t2_1} ^~  (g[c] ~^  s3[1])) &  d; end endcase end end begin if (s3 ^~  5'sh14) begin t2_2 =  b >=  h ^~  (f // y + z
  ? {w0} :  ~^ PS); t2_2 *= {PU}; end end end endcase q2 <= - ((w0[c[2:0]] ? a  :  w0) |  // y + z
  h[7]) ; end
  bit signed [9:0] r3 = 1;
  always @(posedge clk) begin begin if (a /  7 <<  9) begin case ({a, b}) default: begin begin r3 <=  9'(unsigned'(w0)) >  (r1[21] ? a :  a) -  (s3 > 	k[c +: 3]); r3 <=   32'sh665208e4; end r3 <=  c[1:0]; end 3'd6, 0: begin begin if ((5'd31 &&  ~& k) ==  ((h /* x */ ? w0 :
 s3) !=  g[c])) begin r3 <=	 w0 !=  k >>  8; r3 <=	 | ((3 >=  h[16:15]) *  h); end else begin r3 <=  e * 	& (~ r1); end end begin if ((k ==  e) >>>  (d *  k >  k[d[2:0] +: 3])) begin r3 <=  ({PU, a} &&  c <<<  7) > 	+d; r3 <=   w0[6:1] /  8 +  e[7:6]; end else begin r3 <=  'h5c ==  signed'(k) == 	s3[2]; end end end 3'd1, 2: begin case ({a, b}) 2'd3: begin r3 <=  {PU, h[31:29], h} ? $signed(h[25:21] <<  4) :  b; r3 <=  {4{s3[2:0]}} >>>  h; end -3: begin r3 <=  'ha2 <<<  /* x */ 9; end 2'd3: begin r3 <=  ^ unsigned'(d); r3[2] <=  {s3}; end default ; endcase r3[8:8] <=  20'(r1); end 2'd1: begin r3 <=  w0[3:3] === 	'h0 <<<  k; r3[8:5] <=
 a &  (c  && 	e[7:6] ? f[8:5] <=  // y + z
  c :  a &&  e); end endcase r3 <=  ~^ (b >=  c[2:1] ~^  r1); end else begin casez (d[7:5]) 6: begin r3 <=  (k ? b :  a) /  3 >= h; r3 <=  {2{a}}; end 3'b010: begin r3[8:8] <=  f[12:11]; end default: begin begin if ($unsigned(a)) begin r3 <=  ~| ({1{f[12:5]}}? &k :  s3); end else begin r3 <= // y + z
   r1[14] |  w0; end end end endcase end end q3 <= r3 + 1; end
endmodule
