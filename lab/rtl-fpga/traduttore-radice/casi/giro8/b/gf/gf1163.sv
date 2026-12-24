module gf1163(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg [31:0] q1, output reg [3:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input [2:0] y); reg [8:0] t; t = a // y + z
  +  ^ a; t =  ~| h ==  16'd857 === 
      g; t[4:0] *= {1{k[33:26]}} *  a; begin if (& (33'sh1f89eb7f5 <=  d[s3 +: 1]) ? {1'(x[7:3]), y, PS} :  f) begin casez (c) default ; 4'b????: begin t =  (g ? 5'd28 :  b) *  (y>=  {x, g}); end endcase t =  b >  ~^ PS -  h[30:30]; end end if (h) return k; return t; endfunction
  function automatic [9:0] f1(input signed [3:0] x, input signed [2:0] y); reg [8:0] t; t = e ~^  g[d[3:0]] ||  (s3[1:1] ? 2'd1 : // y + z
   d); t >>>= {PU}; begin begin if (~& 20'(9'sh150 ||  f)) begin begin if ((a ||   k[c +: 1]) >>  4 >>>  8) begin t <<= unsigned'(d) ~^  'h3; end end end else begin begin if ((c ===  PS) -  9'd206) begin t ^= k; t *= {1'(g), PU, x[1:1]} >  ($signed(g[d[3:0]])>=  6); end else begin t =  9'(b) ===  & (e[a +: 2] | 
      d); end end t[3:0] =  'h7d8bd54a /  7; end end end if (a // y + z
  <<  7) return e; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [69:0] t0_0 = e; automatic shortint t0_1 = unsigned'(d[5:3]) &&  k >>  | b; automatic logic signed [6:0] t0_2 = ~| f[d[2:0] +: 1] !=  // y + z
  {6'(a), PS}; t0_1[7:7] =  c <<  9; t0_0 =  {4{PU}} &  s3; q0 <= - a ; end
  always @(negedge clk) q1 <= 3;
  reg [3:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]][1:0] <= ~& a >=  b /  4'sd5 // y + z
  * 
~ a; q2 <= m2[s3] * d; end
  shortint w3; always @(*) begin w3 = & (a <<<  3 >>>  /* x */ 0); case (d[7:5]) -1: begin begin if (^  f[8:8]) begin w3 =  e; w3 =  $unsigned(f1(k, s3)); end end w3 =  c  !=  w3[s3 +: 3] %  3; end -2: begin begin if (d) begin w3[c[1:0] +: 1] ^= w3; end end w3 =
       - (& k); end 7: begin begin if ((~^ // y + z
  f >>>  g[13:12]) /  4'sd5) begin w3 += ^ a; begin if ({g[4:4], 6'(w3)}) begin w3 =
 s3[2:2]; end else begin w3 -= {f[c +: 3], b} -  s3 ^  2'd0; end end end end end -2: begin w3 =  c; w3[11:11] += f1(~| (k	|  w3), h ? c :  g); end default: begin w3 = // y + z
   f0(d, 2'sh1 <<<  f) >>>  11; end endcase casex (c[1:0]) 2'b?0: begin begin if (d >  e[7:7] ^  w3 +  w3[11] <<  a +  15) begin begin w3[1] =  g[15:4] <=  k; w3 =  f ? e :  b; w3 =
 int'(int'(a))
      !=  {PS}; end end else begin w3 =  f0(~& (h[d[2:0] +: 4] // y + z
  ||  f), (a ||  c[1]) ~^  (s3 ~^ 
e)); end end begin if (c[3:3] >   w3) begin w3 >>= $unsigned(f <<  9); end end end endcase end
  always @(posedge clk) q3 <= w3;
endmodule
