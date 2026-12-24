module gf2073(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [12:0] q0, output [31:0] q1, output [32:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [7:0] x, input signed [7:0] y); reg [15:0] t; t = (1'd1 /  3 >= 	33'd4676052758) *  a; case (e[1:0] + 1) 1: begin begin if ((h
===  c[0]) /  3) begin case (d[7:5]) default: begin t =  (s3 >>  5) *  (f <<  7) ||  {3{b}}; end -2: begin t -= ^ (g ^  s3[2]); end 3'd6: begin t[12] =  ~ // y + z
  e
===  - (k
      &  y); t =  2'd2 -  (d^  k ^~  g >> 	6); end endcase t =  {a, 11'(f[10:6])} != 	b; end else begin t[13:13] =  b; end end t[12] =  {3{b}}; end 3: begin casex (c) 4'b01xx: begin t =  s3[2:0] ^~  (g[c]  >=  f[12:12] &&  x[2:1] >=  k[d[2:0] +: 4]); t[5] ^= 16'b100101011101011 -  (a ||  d)
&& 	(e[s3] ||  k <  c); end 4'b11x1: begin t[9] =  ((c[2:2] // y + z
  ? g :  e) ? ! k
      :  d) >>>  5; end default: begin t =  ~ (f[11:11] <=  '1) *  (h -  g); end endcase t =  ~ a; end 4: begin t[13:1] *= 'h1 + 
      (g <<  2 <<  /* x */ 0); end 1: begin casez (s3) 4'd3, 1: begin t =  {3{PS}}; end 3'b0?1: begin t =  b !=  20'(a); t[1:0] -= e; end default: begin t =  8'b11110101 ^  11 -  k; end endcase case (c) 1: begin begin if (t &&  e <  /* x */ d !=  PU) begin t =  (f &  7 <<  2) // y + z
  <  (k[37:33] >=  // y + z
  a) >>>   {e, y[4:1], 7'(y[s3 +: 1])}; t <<= & c[c[1:0]]; end else begin t =  s3; t[14:7] =  d	? k :  9'(e[7:7]); end end end -1: begin t *= a; t[4:1] *= y ==  /* x */ t ===  (a ? g :  f *  g[d[3:0]]); end default: begin casez (c) 4'b???1: begin t =  ({h} || 
      + y) ^~  (a != 
x) >=  h; end 4'b1?1?: begin t =  ~^ g[d[3:0]] ^~  h ? int'(t[15:15]) ==  k / 
3'sd2 :  2'b0; end 4'b1?10: begin t[10:8] =  c; t >>= (c[c[1:0]] !=  e ==  b) >=  + (+x); end default ; endcase t[15:15] -= {y, y}; end endcase end default: begin t[c[1:0] +: 1] <<= $signed(b); end endcase t =  y // y + z
  &&  a >=  ~| c; f0 = (d ? $signed(s3[2]) :  5'sh12) ||  e >>  1; endfunction
  wire [19:0] w0 = b !=  g <  (32'shc5517e45 ===  f[a +: 1]);
  assign q0 = a;
  wire [7:0] w1 = h;
  assign q1 = (e ^  g) -  (h ? a :  h[24:20]);
  wire [2:0] w2 = b;
  assign q2 = c[3:2];
  bit signed [9:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else r3 <=  ((w0[c +: 1] ^~  // y + z
  w1) <  e) >>> 	6;
  always @(posedge clk) q3 <= r3;
endmodule
