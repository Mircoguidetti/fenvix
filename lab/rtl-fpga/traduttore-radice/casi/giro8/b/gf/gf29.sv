module gf29_c3 #(parameter N = 5, parameter signed [5:0] K = -4) (input clk, input [3:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = ~y;
endmodule
module gf29(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg signed [3:0] q1, output signed [63:0] q2, output [18:0] q3, output [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [11:0] w0; always @* begin w0 = k[38:38]; begin if (t5'(d)) begin w0 =  11; begin if (f) begin begin w0 ^= b <=  g >= (w0 +  b===  (s3[1:1] // y + z
  ? a :  a)	%  8); w0 ^= $signed(s3 inside {8, [1:73]}); end casex (s3) 3'bxx0: begin w0 =  (d *  PI
<  (w0 ? c :  8'b1001011)) +  c ? $signed(a inside {3, [2:38]}) :  s3; end 3'b?1x: begin w0 <<= (d[6:3] ^  c) <=  {a, PU} <<  b !=  k inside {8, [0:31]}; end 3'b0x0: begin w0[11:11] =  k; w0 =  s3 === a
      <=  (d inside {4, [2:63]}); end endcase end else begin begin if (b /* x */ <<  2) begin w0 =  b >  k; end else begin w0 =  f[1:1] > 
(w0 /* x */ ? b :  d[7:4] >=  a) | 
      $signed(d); end end end end end else begin w0[d[1:0] +: 2] =  $signed(h	*  b); end end end
  always @(posedge clk) q0 <= w0;
  always @(posedge clk) begin : b1 automatic byte t1_0 = ~| // y + z
  (w0
>  d /  // y + z
  '0); t1_0[0] =  w0 ^  unsigned'(b)
>>  9; t1_0 =  g  ? a :  {PS, d, b}; t1_0[3:3] =  g <<  ('1	!=  c>= 
k); begin if (k%  16) begin case (c) default: begin case (c[1:0]) 1: begin t1_0 >>= & {9'(b *  13 *  s3)}; t1_0 -= ! (c +  e[c +: 1]) /  2 *  ((k ===  t1_0 |   k) <  (8'd2 &&  b	<<  9)); end 2'd3: begin t1_0[5:1] =  a >>>   9; t1_0[3:0] = // y + z
   16'shf8d5; end 7: begin t1_0 =  (f /* x */ ||  a? int'(d[c +: 1]) :  a) ^~  {g, h, t1_0}; t1_0[4] <<<= - (! d) ~^  f[12:9]; end default: begin t1_0 =  (e inside {6, [4:54]}) +  k[35:8] >  (t1_0[7:3] ? g ? h :  w0 :  +s3) !=  a +   (h[d[4:0]] >>>  2
? g :  b); t1_0 =  ~&  5; end endcase end 5'd22, 3: begin t1_0[d[1:0] +: 1] <<<= 32'd2482016446; end 4'd14: begin case (s3) -3: begin t1_0 += a; end 4'd7, 0: begin t1_0[3] =  e; t1_0[6] =  ~| (t1_0 /  5); end 3'd5: begin t1_0 <<= f ==  (| (+	t1_0) ||  ~| 33'b11110000000110001001001111010001); end default ; endcase t1_0 += c[c[1:0]] >=  (b ? k :  b ===  32'd552452553) |  f ===  w0[9:8] ^  /* x */ {h, a} ^~  e; end -2: begin t1_0 =  {s3}; end endcase begin if (s3 inside {1, [1:56]}) begin t1_0 *= & (f[11:4] ~^  $unsigned(f) ~^  s3); begin t1_0 =  f *  e[1] ? ~^  w0 :  $signed(w0); t1_0 =  | 6; t1_0[3] =  9'(c ^~  e !=  g); end end else begin t1_0 =  {a} ^  ($signed(f) /* x */ >  h[17:4]) *  (s3  *  $signed(k)); end end end else begin casez (e[1:0] + 1) 1: begin begin t1_0 =  t1_0 // y + z
  >>  b <<<  /* x */ 5 ? | k !=  h *  32'b10010111101100000000000010011000 :  {k[20:3], k, PS}; t1_0[4:1] =  $unsigned((w0
||  g) <<<  0 ? b
%  3:  + (b -  w0[3:1])); t1_0 =  $unsigned(d) <=  f; end begin if (~ // y + z
  a) begin t1_0 |= {1{PS}} /  5; t1_0[7:2] =  (int'(t1_0) // y + z
  ? {d, d}
      : 9'shac) |  & h; end end end 4: begin t1_0 >>>= (a inside {6, [3:35]}) >>>  9; end default ; endcase end end q1 <= (b |  e) +  b >  (PU ^  a) ; end
  wire signed [2:0] w2 = f
      ? h <=  w0[s3 +: 1] :  b;
  assign q2 = ((h ~^  b %  1) &  e) == 
b <<<  5;
  gf29_c3 u3 (.clk(clk), .x((a |  s3) > 	(d ^  ~& b) ~^  (PU~^ 
d[1] ? c[1] >  8'd209 :  w2[2:1])  <<  (k >=  d[2:2])), .y(b ? g *  w0 :  ! (32'b1011011110110100111001001011001 ? w2 :  h)), .v(q3[2:0]), .z(q3[18:3]));
  wire signed [35:0] w4 = ^ s3;
  assign q4 = (| w0[s3 +: 4] -  e) /  2;
endmodule
