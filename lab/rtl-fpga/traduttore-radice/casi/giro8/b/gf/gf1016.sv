module gf1016(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [31:0] q0, output reg [63:0] q1, output reg [3:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input [2:0] y); reg signed [15:0] t; t = y; begin begin if (($signed(h) ^~  (b ^~  x)) <<   5) begin t =  {3{s3[1:1]}}; t =  b  |  {y}; end else begin begin if ({4{2'(y *  ~| h)}}) begin t *= (~ s3 // y + z
  ? 9 :  f) *  g; t[13:13] |= x[c +: 2] *  (t >>> a) ^~  8'shbd; end else begin t =	 ^ b; t |= ~| y; end end t =  {PS, c, f} ? x[1:1] -  (h ===  a) :
       a; end end begin if (k[20:10] ? b
      ==  d[a +: 1] :  d ||  y) begin t[15:15] >>= a <<<  5 ==  (c
>>  2 ===  c); end else begin begin if ((x // y + z
  >  a &  g /* x */ -  t) /* x */ %  3) begin t[6] =  g; t =  '0 ==  a &  16'b110100010010001; end else begin t[0] =  (b ? f :  e[7:6]) ? int'(d ||  b) :  {h[14:7]} <<  PI /  7; end end end end t[c[1:0] +: 3] |= t /  7; end t =  ~
s3[2:2] |  s3; begin if (~& PU ||  // y + z
  4'b1110) begin begin casez (e[1:0] + 1) default: begin t =  k -  (16'b1111100001100001 /* x */ &&  h[c +: 1]); end 1: begin t =  f[d[2:0] +: 4] &  (s3[0] ~^ 
      b ==  k[d[2:0] +: 2]); t = {d, 8'(c >= 8'd235 ==  d /  5'd9)}; end 0: begin t =  x ~^  ~^
e /* x */ ~^  /* x */ g[13:9] <<< 
d >>  1; t[c[1:0] +: 3] =  PU >  g ===  /* x */ {t}; end 3: begin t[5:3] =  unsigned'(d[4] ==  e) /  4; end 3: begin t += ^ g[5:1] %  4; t =  g; end endcase t =  y[2:2] >>>  5 <  d; end end end if ({1{f}}) return g |  b -  e >>  /* x */ 3; return t; endfunction
  function automatic signed [3:0] f1(input signed [7:0] x, input signed [7:0] y); reg signed [4:0] t; t = k &  (g !=  a
? 8'sh63 %  16 :  h); begin if ((~ // y + z
  0 ? g :  PN) >>>  9) begin case (e[1:0] + 1) 0: begin t =  (t<  d &  (y ? x :  b)) !=  {s3, b}; begin t =  c &&  -k[d[2:0] +: 4] -  /* x */ {1{PS}}; t[2] = /* x */  9'(3	>=  a ? k :  c); end end 1: begin begin t =  (t !=  h[4] ==  33'b100111100111001100000111101101000 <=  s3) <<<  2; t[4:3] <<= k ~^ (c ~^  e %  3); end case ({a, b}) 0: begin t =  k >  (32'd2105772593 <=  h >=  f +  k); t =  !  9'(e) ? 8'sh3f /* x */ |  k +  g[14:0] : c[0]; end 3'd1, 1: begin t =  {x, g[d[3:0]], t}; end 2'd0: begin t[3:2] >>>= t %  8 % 
      5'd9; t =  c ===  {1'(f), t}; end default ; endcase end 4: begin t[4:4] -= y; t[4:4] =  (s3 <  '0) +  (f <=  a) ^~  x; end 3: begin t[0] >>>= a ? k[d[2:0] +: 1] : // y + z
   e >  e[d[2:0] +: 3] ==  k[c +: 1]; begin if (& b) begin t ^= - x[1] >>>  ({3'(s3[2:1]), a, PU}  >>>  (t
? a :  s3)); t[4:3] =  y +  g %  5; end else begin t |= y !=  (t ~^  s3 ===  a); end end end default ; endcase end end t[3:0] =  g[13:13]	+ 	b; if (16 +  d) return c ? (c /* x */ >  b) %  7 :  byte'(PS)==  + b; return t; endfunction
  wire [35:0] w0 = k >>>  17 <  (f[9] ~^  s3[2] /  5'd9);
  assign q0 = {3{e[d[7:5]]}};
  reg signed [15:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 55; else r1[10:7] <=  f0(a, t5'(h[g[4:0]]));
  always @(posedge clk) q1 <= r1;
  logic [6:0] r2;
  always @(posedge clk) begin r2 <=  e ^~  d[5:5]; q2 <= r2 ^ d; end
  bit [5:0] w3; always_comb begin w3 = {PS, e}; w3 =  ! b; begin if (c	-  (b >> PS)) begin begin if (k[23:18]) begin w3 =  (13 ||  t5'(9)) &&  c !=  b ==  d; end end end end end
  always @(posedge clk) q3 <= w3;
endmodule
