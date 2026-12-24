module gf1117(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [32:0] q1, output reg signed [63:0] q2, output [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [3:0] x, input signed [2:0] y); reg signed [8:0] t; t = | d; begin begin case (d[7:5]) 4: begin t =
 g[14:14] ? s3 : g; t[3] += $unsigned(k ^  f ? PN ? a :  h :  1'b1 ^  k[c +: 1]); end 4'd13, 3: begin t -= a; end default ; endcase end begin if (c >  h[27:2]) begin t =  $signed(g); end else begin begin if ({6'(s3 !=  a)} ^~  5'b11111) begin t =  & (16'd7044 >>  2'd1 >>> 	(c <=  a)); t[c[1:0] +: 2] |= (h &  s3) >=  int'(~ c); end end case (e[1:0] + 1) default ; 3: begin t =  s3 -  f[a +: 2]; end endcase end end case (e[1:0] + 1) 2: begin t <<<= e	>=  (c &&  '1 ~^  a); end 2: begin t =  (b ? x:  ~^ 16'd58125) ? e ===  ~|
      9'd353 // y + z
  :  h >  h; case (c) 3: begin t[8] &= ~	c[0]; t -= a; end default: begin t ^= (b ^  d) /  3'sd2; end endcase end 4: begin case (e[1:0] + 1) 0: begin t >>>= a; t =
       t5'(~^ x[2:0]) ==  {PU, b}; end 1: begin t =  (k ~^  h)  >>>  1; end 1: begin t =	 t[6:6] ? b // y + z
  >=  e  :  PI; t[8] =  {PS, b} /  2; end 4: begin t[7:7] *= g; t[6] =  t[a +: 4] // y + z
  <=  (9'd72 ? s3 :  h) /  3'sd2; end default: begin t[7] =  4'she; end endcase end 2: begin t =  14 <=  f; begin t =  $signed(t /* x */ %  5); end end default: begin t[7:7] ^= (y ? x :  e[1:0])	<  a <=  // y + z
  f; t[d[1:0] +: 2] =  | s3 ? 1'sh0 :  d[3:2]
/  4 ? ! x // y + z
  :  f[10:7]; end endcase end if (~& 5'sh10) return f[11:11] +  t; return t; endfunction
  function automatic [7:0] f1(input [10:0] x, input [2:0] y); reg [15:0] t; t = b ? (f ? b :  1'sh0)  >>>  9 :  x+  k[29:21]; t[0] -= & (b ? 8 :  k) /  7; t[14:13] =   {4{12'(s3 -  (b !=  k))}}; f1 = ~^ ((a && 
      y) -  b); endfunction
  always @(posedge clk) begin : b0 automatic logic signed [32:0] t0_0 = (~^ h ==  (k ? PU :  k)) >  f; t0_0 >>= s3[1:1]; begin if (a) begin t0_0 =  $unsigned(h); t0_0 =  f <<  // y + z
  (d | $unsigned(f[12:2])); end end t0_0[c[1:0] +: 2] =  d
< 
s3 <  unsigned'(d) ~^  f[12:12]; q0 <= | b >>>  8 <  PS ; end
  logic [69:0] w1; always_comb begin w1 = & (~^ PU); begin if (k |  PN
~^   (d[6:5] ^ s3)) begin w1[48:15] =  ~^ ('h6008324c <  (a ~^  // y + z
  17)); end end w1 += (h ||  3 >>  17) ^~  b; end
  always @(posedge clk) q1 <= w1;
  always @(posedge clk) begin : b2 automatic logic [69:0] t2_0 = w1; t2_0[58:1] = /* x */  f1(a, d <=  (e ? c :  'h3c)); t2_0 >>= | ($unsigned(h) |  // y + z
  t2_0); q2 <= w1 >  a +  t2_0 ? | f[8:0] >  5'd1 -  f :  k[39:35] ; end
  wire [35:0] w3 = ((f ? w1[a +: 3] :  g) ^~  f) %   1;
  assign q3 = f1(a &  a, d[c +: 1]);
endmodule
