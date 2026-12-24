module gf2045(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [63:0] q1, output [0:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input [7:0] y); reg signed [15:0] t; t = (PU /* x */ ||  a) >  signed'(c ===  t); t[10:8] += 3'd4 ~^  h ~^  k; casex (d[7:5]) 3'b111: begin begin t =  f[7:5] /  4; t = // y + z
   a ? t <<  f <<  5 :  {10'(s3 ? 12 :
 k), PS, a}; end t =  1 ===  /* x */ | a ===  (h[d[2:0] +: 4] |   b); end default: begin t[13:3] =
       (h ? 8'shb5 ? k :  x :  c) <= 
~| (d -  a); t |= $signed(~& (c <<  1)); end endcase t =  'h92 +  ~ (y &&  y); if (a) return | (k >  f	===  (e  ? h // y + z
  :  d)); return t; endfunction
  bit signed [9:0] w0; always_comb begin w0 = - f; begin begin case (s3) default ; 4'd12, 2: begin w0 *= ~| c <  c; end 4: begin w0 |= {PS, h, w0[5:3]}; w0[c[1:0] +: 1] *= a &  s3; end endcase w0[5:5] =  16'd41094; end w0[7:7] =  f /  2; end w0[d[1:0] +: 3] =  t5'(s3) >  + f !=  w0; end
  always @(posedge clk) q0 <= w0;
  reg signed [3:0] r1;
  always @(posedge clk) begin begin if ((e ~^  /* x */ b) >>  9 <  h) begin r1 <=   (g[10] ||  c) >=  d <<  2; r1 <=  ((s3 ? d[6:4] :  s3) ? a ? 15 :  s3 :  d[7:7]) *  g; end else begin begin if (k >  (s3 ^~  0) <<  (a &&  f[12:10])) begin begin if ((d[4:1] ? PN
*  13 : /* x */  h[16:10]) &  (a &  f[6:1]) <<  3) begin r1 <=  k
-  a !=  ((15 ? c :  f) ||  h >  c[0:0]); end else begin r1[3:0] <=  & ({w0} ===  g); r1 <=  4'($unsigned({f, k})); end end end else begin begin if (d >  e) begin r1[3:1] <=  b  ? c[c[1:0]] :  w0; r1 <=
       $unsigned(b); end else begin r1 <=  b; r1 <=  g
      !=  g; end end r1 <=  ! (d	|  f)
      *  c; end end r1 <=  ~ (~& (d[5:0] >>>   h)); end end q1 <= r1 ; end
  wire [7:0] w2 = ~^ (PU<= 	e[d[2:0] +: 3]) |  f[s3 +: 4] >>  1;
  assign q2 = 5;
  logic signed [47:0] w3; always @(*) begin w3 = h[11]; w3[15:15] =  +
(k[s3 +: 2] ||  e); end
  always @(posedge clk) q3 <= w3;
endmodule
