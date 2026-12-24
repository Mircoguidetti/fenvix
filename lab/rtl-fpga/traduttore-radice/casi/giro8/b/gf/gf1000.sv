module gf1000(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output [12:0] q1, output reg [32:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [7:0] x, input signed [7:0] y); reg signed [15:0] t; t = x <  {4'(s3), 9'(x[s3 +: 4]), h}; begin t[c[1:0] +: 2] <<= (b ? t :  5'sh19) /  2; t[d[1:0] +: 2] ^= $unsigned(PS) !=  10; t[1] =  x; end t =  a /  2; if (- {h, f, 5'(c)}) return (s3 ? d[3] :	 t) >>  (f[9:5] ^~  g[11:11]) ? h :  g +  (x <<<  7); return t; endfunction
  function automatic [9:0] f1(input signed [3:0] x, input signed [2:0] y); reg [8:0] t; t = int'(c); begin if ({a, PS}) begin begin if (((h ? f // y + z
  : /* x */  d) ~^  h[23:14] !=  g) %  5) begin casex (s3) 3'b?1x: begin t =  3'd3; t[4] -= ($unsigned(e[6:6])  &&  b) ^  y; end 3'b??0: begin t =	 (k[4] ===  g
? t[a +: 3] >>>  0
:  a) &  (f ? d :  a >  9'd442); t =  ({1{x}} ^~  x >>>   2) <=  f; end default ; endcase begin t += - a; t[0] =  e <  c; t[6] |= 9'(x); end end else begin begin t =  {4'(s3[2:0]), b}; end begin if ($signed(c)) begin t &= a; end end end end case ({a, b}) default: begin t &= $unsigned(f[d[2:0] +: 1] -  g[a +: 4]); begin if (x[2:2]) begin t ^= ^ h |  h; t =  g / 5 >>>  1 ? h[21:10] :  d; end else begin t[7:1] =
 9'(h) <<<  5; end end end 2'd1: begin begin t >>= s3 | (s3 <  '1 ? a :  d); t |= y *  h[23:5] && 
b; end end -1: begin t =  h[21] +  'h4 >>  9; casex (s3) 4'd8, 1: begin t >>>= ! {b, 3'(16'shc6d9 <<<  4)}; t |= (x <<  k) %  7 ||  x; end 3'b01?: begin t <<<= ((c[3:0] &&  'h1) <  unsigned'(f)) >>  (g &  e >  c); t =  $unsigned(! /* x */ y); end 3'bx0?: begin t -= t[4:1] &  g >>>  2 >>>  // y + z
  1; t <<<= {10'(~^ /* x */ c), f} <=  $signed(b); end endcase end endcase end else begin t -= ! t; end end f1 = x; endfunction
  logic [32:0] r0;
  always @(posedge clk) begin r0 <=  c ^~  e; q0 <= r0 ; end
  wire [35:0] w1 = e *  (g[d[3:0]] +  h);
  assign q1 = (k <=  r0[19:18]
      ^  e[4:0]) *  a;
  reg signed [7:0] m2 [0:7]; always @(posedge clk) begin m2[s3] <= $unsigned(4'(k[38:37])); q2 <= m2[s3] >>> 1; end
  reg [11:0] r3 = 1;
  always @(posedge clk) begin r3 <=  ~& b; q3 <= r3 ; end
endmodule
