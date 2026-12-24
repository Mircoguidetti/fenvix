module gf2061(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output signed [32:0] q1, output reg [7:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [7:0] x, input [7:0] y); reg [4:0] t; t = (f ? 'hdb < 	t :  s3 >=  y) &  a <<<  3; t += s3 /  5'd9 ^  (c // y + z
  <<<  5 ? g :  signed'(c)); begin if (d >>  6
? 6 >>>  f <  signed'(x) :  x[s3] === 	h >  f) begin begin if (d) begin begin if (y) begin t[2:0] ^= |
(~| // y + z
  c) ||  b &&  a; end end case (s3)  -1: begin t =  h; end endcase end else begin begin if (~^ (f ||  9'sh28 ? {e} :  g[15:13])) begin t *= $unsigned(g[10]); t[1] =  d >>  // y + z
  5; end else begin t =  k <  s3; end end end end end else begin t =  ~^ h[31:27] <<  (e[7:4]
      >=  // y + z
  e); end end if (a) return d[4:0]	<< 
      2; return t; endfunction
  function automatic [7:0] f1(input signed [7:0] x, input [2:0] y); reg signed [4:0] t; t = y | 	x[d[2:0] +: 4] ||  8'sh7c ||  $signed(! c[c[1:0]]); casez (e[1:0] + 1) 0: begin begin if (e[c +: 4]) begin begin t =  $signed(^ k)
&&   f; t =  20'(c); t[4:4] &= x
      +   ^ f |  // y + z
  (s3 ||  d[7:3] || 
      {e, PS, PS}); end end end case (c) default: begin t =   {PS, g, g}; t =  ~&h; end -2: begin t =  ~^ e; end -2: begin t -= ~ (d[d[7:5]] |   c &&  b); end 4'd4: begin casex (c[1:0]) 2'd3: begin t[4:4] =
 b ===  // y + z
  (g[15:10] ? !
d :  & s3[2:1]); t |= 4'(f) ^ 
      (k[35:35]  ? d :  4'd10) &&  {1{g}} ===  20'(a); end default ; endcase t =  s3; end 4'd11: begin t <<= d[7:2] ? t ===  g :  g[14:11] ||  g; t =  a <=  f[5:0]; end endcase end 3: begin begin if (b) begin begin if (20'(e <=  + x[3:2])) begin t <<<= (('h23b15080 && 	e) <  8'b10100) *  ((6 ? e[7:7] :	 x) ? k // y + z
  ^ 
t[1:1] :  d <  k); end else begin t[1:0] =  0; t =   a*  g[9:8]; end end t =  c[3]; end else begin begin if (('h6 ? 9'sh1a1 :  s3) * 
      y[2:2] ~^ 	(b >=  x |  g)) begin t[4:4] =  a; t += x[6:1] !=  e |  c ~^  t ||  x[a +: 1] +  h; end end t &= 8 ==  x; end end end 4: begin t =  e; t[3:0] += ~| g; end 2: begin begin if (c) begin t =  'h5 >> 2 ? c[2:1] :   e !=  (b ||  y); begin if (9 ? e >>  7 :  g[15:14]) begin t[2:1] =  ((e /* x */ ? c :  2'd2) // y + z
  ? b :  2 ^~  h[29:23]) >  (9'd392 ^  8'd6); end end end end end default: begin t =  $unsigned(y	<<<  e); t[3] &= y > '0 %  4'sd5>>  1; end endcase f1 = s3 ===  !k; endfunction
  reg [3:0] m0 [0:7]; always @(posedge clk) begin m0[g[10:8]][1:0] <= (h ^~  e)
>=  16'shfcdf; q0 <= m0[h[2:0]] ; end
  wire signed [7:0] w1 = f >=  (b ? k : /* x */  a);
  assign q1 = 32'd2918902810 %  7 *  ~& ('h1 <<  0);
  always @(negedge clk) q2 <= f1(h, 6 ===  b) == 	c %  7;
  reg signed [30:0] r3;
  always @(posedge clk) begin r3 <=  - (| d[5:4]) <=  ((g[9:6] ^~  g) === 
      s3); q3 <= r3 ^ d; end
endmodule
