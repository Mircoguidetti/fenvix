module gf1175(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [12:0] q0, output reg signed [3:0] q1, output reg [31:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [19:0] w0 = - b;
  assign q0 = k <<<  3'd7 >>>  5;
  reg signed [2:0] w1; always_comb begin w1 = g; casex (d[7:5]) 3'b0x?: begin begin if (a /* x */ ? (f >=  f) %  3 :  k[19:17]) begin w1 =  {7'(a)}; case (d[7:5]) 5: begin w1 -= (f[12:11] !=  h[22] &  h[7]) <<  5; w1 =  s3[1]; end -2: begin w1 *= (b >  k[35:6]) >>>  4 &&  h; end default: begin w1[2:2] =  + (f ^  (d ||  g)); end endcase end else begin w1 =  w1[2:1] ? k[s3 +: 1] -  d
      &  {8'('h76), c, f[9:2]} :  s3; end end end 3'b00x: begin w1 |= a; end endcase casex (c[1:0]) 3'd1, 2: begin w1 = + (b /* x */ ||  // y + z
  h <<  0); w1 =  w0 >>  f; end 3'd6, 3: begin case (c[1:0]) -2: begin begin if (~& ((f ? s3[2:2] :  k) ? w0 :   s3[1:1] *  f)) begin w1 =  {f[12]} %  4; w1 =  k <  (! f ^~  b -  d); end end begin if (int'(w0~^ c	>  g[c +: 2])) begin w1 =  b; w1 ^= b; end else begin w1 =  $unsigned(32'd2407787216 ? f[12:1] :  c[2:0]) ~^  s3; w1[0] =  g? d :  & /* x */ (f <<<  0); end end end -1: begin w1 ^= e >>>  e; begin if ({3'(f[8:5])}) begin w1 =  b; w1 =  {d, s3, 7'(w1 *  w0)} +  h; end else begin w1 =  17 % 	4'sd5 ? d <<  9 :
       ~ (h /  16); w1[2] =  ({PS}||  f) &&  h *  k[28:15]; end end end default: begin w1[2:2] =  $signed(h ==  PI) >>>  1; end endcase case (c) 5'd29, 0: begin w1 =  $unsigned(k>>  d); end default ; endcase end 2'd2: begin case (s3) default: begin begin w1[1:1] >>= (c|  c[0:0]) >=  c; w1 =
 (g | 
      w1[2]) >=   e // y + z
  >=  | e %  2; end begin if ((6 >  k[d[2:0] +: 3] %  2) -  (5'sh19 ||  a * 	s3)) begin w1 >>>= (a ? s3 : // y + z
   f[12:7])
      &&  (e ? g :  17) %  4'sd5; w1 =  (f !=  17 !=  h) >=  g[10:8]; end else begin w1 =  (d ~^  | w0) +  (b >>>  2); end end end 3'd0: begin begin if (| /* x */ (a
<=  w0[18:17]) ^  (e ? c[0] :  g)) begin w1 =	 PN ===  /* x */ w1 &&  ! k[33:24]; end end w1 =  h >=  ({PS, 12'(e[c +: 1])} ~^  a); end 3'd5: begin w1[0:0] =  & a !=  c; begin if (h[s3 +: 2] >>>  $signed(c[c[1:0]] >=  w1)) begin w1 =   c >>  9; w1 =  & (s3[2:2] ? s3 : w1) // y + z
  ==  $unsigned(w1); end else begin w1 >>= ~| {9'(8'b110111), PU}; end end end 3'd1: begin w1[0] &= k != 
      w0 +  2 ^  a; begin if (f) begin w1 += $unsigned(b) % 
16; w1 = e; end else begin w1 =  d; w1 -= (b ||  1'sh0 ? 3'd5 :   f[7:5]) >=  (17
<=  14 ||  a); end end end 3: begin w1[2:2] =  w1 >= 
      ~& e[6:3]
^~  (g !=  k[29]) >=  $signed(h); end endcase end default: begin w1 =
 (2'b1 ==  k) >>>  6
==  s3; end endcase end
  always @(posedge clk) q1 <= w1;
  logic signed [69:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else r2 <= {PS};
  always @(posedge clk) q2 <= r2;
  logic [7:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 76; else begin if (w0) begin r3 <= h[g[4:0]] ~^  /* x */ (5'd20 ? d[4:2] /* x */ :  a) >=  g[15:14]; r3 <=  c[1]>>>  1 <  b; end end
  always @(posedge clk) q3 <= r3;
endmodule
