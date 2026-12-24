module gf1166(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output signed [32:0] q1, output reg [63:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input signed [7:0] y); reg signed [15:0] t; t = x[4:4] !=  e[d[7:5]]; t =  f ? k ^  x[2] :   '0; f0 = b -  h; endfunction
  logic [11:0] w0; always_comb begin w0 = g &  g /  8 &  (s3 >  g) % 2; begin if ($unsigned({g})) begin casex (c[1:0]) 2'b01: begin w0[11:4] =  {6'(c ||  s3)} /  5'd9; begin if (c /  7 ===  (32'sh396743ac %  5'd9 ~^  f)) begin w0[11:0] &= (~
      1'b1 // y + z
  <=  (9 // y + z
  ~^  g[15])) +  5'b100; end else begin w0 *= {d, w0} >>>  4 ? PI : f; w0 =
 (h ? f :  13) >  (! a ===  c >>>  3); end end end 2'bx0: begin begin w0[11:11] =  d[7:6] >=  (g >  3'b10) |  w0[10:5]; end end default ; endcase end else begin w0[10:10] =  f ==  (b ==  (g |  a)); begin if ((5'sh17 &&  a !=  /* x */ k) ===  a) begin begin if ({3{7'(14)}} ? a <<< 
9 :  '0 /  5'd9) begin w0[5:0] <<= ^ a ~^ (s3 ~^   b); w0[d[1:0] +: 4] <<= a; end else begin w0[c[1:0] +: 4] =  e !=  (a? f  : /* x */  d) /* x */ &&  a; w0[5] =  ('h5abccf ^  s3) >=  0 &  (e	||  'h2); end end end else begin casez (e[1:0] + 1)  4: begin w0[7:2] =  k ~^  (g ||  h +   a); w0 -= c <  (k >  3'b11) ==  f[s3 +: 4]; end 3: begin w0 -= $signed({b, e, d}); w0 =  k; end endcase w0[8:5] =  f0(a, {1'(k), e, 8'(k[a +: 4])} /* x */ -  (a &&  g)); end end end end end
  always @(posedge clk) q0 <= w0;
  wire [35:0] w1 = g ~^  ~  5;
  assign q1 = {a, w0, PS} !=  (a * 
      k &&  // y + z
  h ===  '1);
  reg [3:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[s3][1:0] <= {h, PU}; if (b) m2[s3][3:2] <= 16'd8374 ? (h ? 3'b100 :
       h) ~^  s3 :  b; end q2 <= m2[s3] ; end
  always @(posedge clk) begin : b3 automatic logic [11:0] t3_0 = w1[15:12] // y + z
  >=  ((e ? b :  k[28:28]) ^~  & c[3:3]); automatic logic [32:0] t3_1 = $signed($unsigned(9'shd7) -  h); automatic logic [0:0] t3_2 = h
>>> 	3 ==  (a !=  14); begin t3_1[c[1:0] +: 2] =  ! h; case (s3) default: begin begin t3_0 =  ^ (f &  g); t3_1 >>>= h <  w0; t3_2 =  (t3_0 &  h) >>>  5; end t3_2 =  h[21:21] <  (t3_0 <  h[9:7]); end 4'd5, 1: begin begin if (t3_1[26:17]) begin t3_1 =
 f[8:6]; t3_2 =  $signed(~& e[7]) /  7; end end t3_0 =   g ? {3{e[c[2:0]]}} :  t3_0[5]; end -1: begin t3_2 =  d ^ ~ // y + z
  (t3_2 ^~  t3_2); t3_2 += (6 >=  {s3, 11'(e[s3 +: 4])}) +  (h ~^  d ~^  w1); end endcase end t3_1 =  a <<  8; casex (e[1:0] + 1) 2: begin t3_2 =  (w0[a +: 1] -  e /* x */ ^  t3_1) ===  c <<  9; end 4: begin casex (s3) 3'b?1x: begin begin if (f[8:3] >>>  /* x */ f) begin t3_1 = // y + z
   unsigned'(d % 
      2) ===  a; t3_0[c[1:0] +: 3] =  (w1 * 
      a !=  t3_1[3:2]) <=  PI; end else begin t3_2 =  $unsigned(d) -  (s3[1:0] ^~ 	t3_0); end end end default ; endcase begin t3_2 =  $unsigned(b); t3_1[26:7] =  h <<<  6
      ? h <<  4 >  (e ? w0 :  g[9])
      :  w0 /  1 ===  k; end end 3: begin t3_0[9:8] =  w1[30:3] <  (w1 ~^  h); t3_1 =  & f0(t3_0, t3_1); end default: begin t3_2 =  ! (d < d[6:0]); end endcase q3 <= {s3} ? h +  h :	 t3_1 ? t3_1 :  g ; end
endmodule
