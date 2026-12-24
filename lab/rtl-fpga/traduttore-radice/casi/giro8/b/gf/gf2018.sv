module gf2018(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg signed [32:0] q1, output reg [7:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input [2:0] y); reg signed [15:0] t; t = + {4{g}} <=  + (a +  x[9:5]); t =  (b ? s3 : // y + z
   a) >>  2 /* x */ !=  (b ==  a); begin if (x >  (x &  g) &&  e) begin t =  {c, 4'(a), t}; begin if ((d ||  s3)  >  g) begin t =  (('hdd ? s3 :
 8'd165) &  (c? g :
       y[1:0])) %  5'd9; t[11:11] =
 y; end end end end t =  e[d[2:0] +: 3] ==  h !=  y; f0 = ^ s3; endfunction
  shortint r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else begin if (h[15]) begin casex (s3) 3'd3: begin casex (c) 4'bx0?x: begin r0 <=  + (^ (e &  c[c[1:0]])); r0 <=  15 +  s3; end 5'd8, 2: begin r0 <=  (a ? a :  d) /  1; r0 <= /* x */  ~ $unsigned(h)~^ 	f[d[2:0] +: 1]; end 4'b00x?: begin r0 <=  4'(d ^  g[13:7]) <<<  {s3}; end default: begin r0 <=	 {f, PS, d[c +: 1]} ? 5'd10 ===  7 ? a :  k[7:0] *   5'b0 :  b; end endcase end 3'b11?: begin r0[d[1:0] +: 1] <=  s3 >=  d %  8 && 
      c % 	5 >  f[d[2:0] +: 1] <<<  8; case (e[1:0] + 1) default: begin r0 <=
       f ? $unsigned(4'sh4) :  k[29:26] !=  32'b10111101101000000101001111011100 ===  /* x */ h; r0 <=  d >  (c ? 1 % 	1 :  f <=  d); end 4: begin r0 <=  | (k[8] ^~  a); end 1: begin r0 <=  $unsigned(e) |  c >=  d[0:0]; r0 <=  f0(e, (k <<  5) %  3'sd2); end 1: begin r0[15:7] <=  e <  f0(e, d[0]); end 3: begin r0 <=  +
      $signed(g[d[3:0]]) ? g -  d :  (9'shbc  &&  d) ^~  {e[7:2], a, k}; end endcase end default: begin begin if ((b ? k :  2'd1) ^~  {f}) begin r0 <=  s3 >>>  13; end end end endcase end end
  always @(posedge clk) q0 <= r0;
  logic signed [2:0] r1;
  always @(posedge clk) begin r1 <=  (b *  r0 ? 'hd2	:  b) <<< 
d[5:0]; q1 <= r1 ; end
  always @(posedge clk) begin : b2 automatic bit signed [9:0] t2_0 = h ? h :
 32'd1612556802 -  ~| b; automatic logic [3:0] t2_1 = (a ? 1'sh1 : /* x */  c) ||  g; t2_1[2:2] =  {9'(d*  9'd65 /* x */ %  4), PS, 12'(k[31:21] <  c)}; t2_1 =  k; t2_1[3] =  r0 !=  (r0[5] <<<   2) * 	c; begin if (^ e) begin begin t2_0 =  ~^ {4{t2_0}}; begin if ($signed(b) /  2) begin t2_1 =  signed'(a) ||  b; end end end end else begin t2_1 =  {k, PU, 10'(b)}; end end q2 <= a ; end
  logic signed [0:0] r3 = 0;
  always @(posedge clk) begin r3 <=  byte'(c >= 	1'sh1); q3 <= r3 + 1; end
endmodule
