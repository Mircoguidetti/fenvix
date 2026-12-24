module gf2055(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [12:0] q0, output reg [31:0] q1, output reg [63:0] q2, output [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input [2:0] y); reg [15:0] t; t = b ===  k; begin begin casex (c) 4'b1x?1: begin t =  - (^ a !=  (x[3] ? k /* x */ :  c)); end 4'b110?: begin t = // y + z
   'h74 ~^  (17 <  t[d[3:0]]) <<  6; t =  (a !=  g &  s3[1]) ===  e; end -3: begin t[12:8] =  - 8'sh9b; t -= (a |  b) != 
~& g >>   0; end default: begin t =  $unsigned(0) <  (12 |  b ||  t[13:10] %  7); end endcase end t[10:8] =   d ^  e /  4'sd5; t >>>= ^ {PU} +  (c ~^  y); end f0 = {2'(c), a} ||  16'sh5967 <  a; endfunction
  wire signed [35:0] w0 = ^ (k *  d);
  assign q0 = h <   f /* x */ ? | a :  ~ c;
  always @(posedge clk) begin : b1 automatic logic [6:0] t1_0 = f0(g
& 
(a ^  g), ~^ {2{8'(b)}}); begin if (s3) begin t1_0 =  signed'(~| w0); casez (e[1:0] + 1) default: begin t1_0 =  e +  k  <<<  2
      ? f[s3 +: 4] :  k /* x */ <<<  9; t1_0[6:3] =  4'b101 +  // y + z
  (t1_0 &&  g[c]) ? 7 :  $signed(w0); end 4: begin begin t1_0 =  b >>  3
&  (b ||  e[4:0]) <  (d ^  t1_0); end end 1: begin t1_0[0] =  (a
      -  b &  e	<<  6) -  g; end 0: begin t1_0 =  + (g > 
      t1_0 >  '0 >>  8); begin if (e ~^  c) begin t1_0[5] =  (g[s3 +: 4] ^  16'b1111100010011001) -  ~| // y + z
  c -  (a +  c ? a |  s3 /* x */ :  & s3); end end end endcase end else begin begin begin t1_0 =  e[7:3] >>>  6; t1_0 =  | (k[a +: 3] ? t1_0[4:2] >>>  8 :  b ~^  c); end t1_0 -= e ? 'h6dbae71b <  4 :  a||  b ^  e; end case (c) 4'd9: begin begin if (g[c]  >>>  (a // y + z
  > c[3:1]) |  ~| w0) begin t1_0 >>>= $signed(t1_0); end end end 4'd5: begin t1_0 = /* x */  ((15 ^~  b) >  a <<<  g) %  2; end -3: begin begin if (s3[2:2]) begin t1_0 =  - {4{PU}}; end else begin t1_0 &= (e ? b :  k ===  c)	<<   6; t1_0 =  {e, PS, h}; end end begin t1_0[6:4] =  $signed({t1_0}); t1_0[3:1] =  {a, PU, 3'(k -  33'b111100111010100011101000000110010)}; t1_0 |= (f[c +: 3] ? k  :  e) ? d :  k[31:24]; end end 4'd0: begin t1_0 =  ~^ a; begin if ((e
      ? w0 :  g[12:12] <<<  d[7:1]) <  {k} <<  1) begin t1_0 =
 | /* x */ h; t1_0 <<= ! 'h5 &  a /  5; end else begin t1_0 =  $unsigned(| (c <<<  6)); t1_0 =  k[37:36]	? c /* x */ :  $unsigned(c) +  s3; end end end default ; endcase end end begin t1_0[4:3] <<= {4{PS}}; end t1_0 =  b; begin if (1'b0 // y + z
  ===  ((h ? h :  c) &  h)) begin t1_0 =	 (d ? e[7:4] : e[c +: 1] -  f) ^  $signed(b <  d); end else begin t1_0[4:4] = /* x */  b <=  (b ||  a) *  s3; begin begin if (20'($unsigned(f)) ? h :  a<<  8) begin t1_0 =  h *  c[3:3]; end else begin t1_0 =  w0[a +: 2] >  $signed(a); t1_0[6:6] =  - t1_0 ? g[6:6] :  g; end end t1_0 =  ((13 ==  b) <<< 
      4) // y + z
  /  /* x */ 8; end end end q1 <= {k, a, PU} ; end
  int r2;
  always @(posedge clk) begin begin if ((c[c[1:0]] ? w0 :
       'h6) >  ~ f <=  a) begin r2 <=  {c}; end end q2 <= r2 ; end
  wire signed [2:0] w3 = k[a +: 2] ^~  (s3 *  e ~^  /* x */ 8'sh76 <=  b);
  assign q3 = & d;
endmodule
