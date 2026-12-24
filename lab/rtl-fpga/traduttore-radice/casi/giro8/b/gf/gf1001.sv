module gf1001(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg signed [0:0] q1, output [31:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [3:0] x, input [7:0] y); reg [15:0] t; t = g; t >>>= $unsigned(a); begin if (5'd24 ==  ('h434f49c4 ? x :  b) |  $signed(b)) begin t =  x // y + z
  <= 
y ||  ~ k ? a :   int'(c[3]) *  k; t |= ! c; end else begin casez (s3) 3'b11?: begin begin if (d[c[2:0]]
<<<  5 /* x */ ^~ 
t[s3 +: 2] >  (c[c[1:0]] <  b)) begin t -= $unsigned(! (+ c)); end else begin t[2] =  {PS, s3, PU}; end end begin t *= b !=  ({s3, e} ~^  - PS); t =  {1{d[a +: 4]}} ? s3 :  {f, f[12:12], 11'(y[c[2:0]])}; t =  PI <<<  4; end end 3'b111: begin t[15:1] =  ! (! (PS ||  c[3:3])); end default: begin begin t <<= (s3 >=  (t <  h)) %  1; t =  {PS} /  5'd9; t <<= t ? t[15:15] ? y :  k // y + z
  <<<  0 :  $signed(^ PU); end end endcase t =  ! 33'd729870887 ==  y[5:0]; end end t[11] = /* x */  'h3a ^  b; f0 = a  <=  // y + z
  (d !=  y[7:7])
      %  4; endfunction
  always @(posedge clk) begin : b0 automatic logic [6:0] t0_0 = e; casez (s3) 3'b100: begin case (c) 5'd30, 1: begin t0_0 =
 b &&  1'd0 ? $signed(t0_0 <=  19)
      :  {3{t0_0}}; begin if ($unsigned('h6c7e6b80)) begin t0_0 =  ~ (k[d[2:0] +: 1] %  5'd9 ~^ 	!  g); t0_0 =  c ^  (t5'(g[a +: 3])
      ? g && 	k :  8); end else begin t0_0 =  c; t0_0[4] -= (h ===  t0_0) <=  b; end end end 6: begin t0_0 =  (~& k	>>  c) +  /* x */ (f >=  e); end 1: begin case (s3) 4'd2, 3: begin t0_0[1:1] &= | c ||  h ^  g[8:3]; t0_0 =  byte'({PS, b}); end 3: begin t0_0 =  (h |  $signed(g)) >  a >>>  1; t0_0 += (c | 	h) ^  a; end 4: begin t0_0[3:1] <<= int'(k) /  5'd9; end 4'd5, 2: begin t0_0[6:6] += + e[1:1]; end endcase end default: begin t0_0 =  c > 
(a /  8 &  (9'sh14d |  h)); begin if (k ? t0_0 :  unsigned'(b)) begin t0_0 =  {b, s3} <  e[6:3] > 
      f0(5, a ? g :  9'd415); t0_0 >>>= | (b | 
      t0_0); end end end endcase t0_0 ^= (h	&  s3 ? k[s3 +: 1] :  t0_0) ^~  (t0_0
      ~^  ! d[s3 +: 4]); end 3'b00?: begin t0_0 =  g -  {8'(b)}; end 2: begin begin if (! b) begin t0_0[5:0] =	 f0(15, 16'shef55) ^~  g >> 3; t0_0 =  (& d &&  c[2:0]) &  k; end end begin if ({e, d[d[2:0] +: 1], 10'(t0_0)} ^~  h[27:26]) begin t0_0 =  s3; t0_0 >>>= ~^  s3<  k[19:18]; end else begin t0_0[2] =  e[3:2]; t0_0 =  (a <=  c[1:0]) + 
      s3[0:0] ? f[3] : c /  4'sd5 |  a; end end end endcase t0_0[3] ^= & // y + z
  k; begin begin t0_0 += ({12'(a), PS, a} ? h :  $unsigned(g)) // y + z
  >>  4; begin if (f *  (d[5:5]
      <<  8)) begin t0_0[3:2] =  t0_0; end else begin t0_0 =  $signed(c)  ^ 	t5'(f)
||  byte'(k); t0_0 -= d; end end end t0_0 =  c[2:1]; end q0 <= a ? e :  8 ? c :  d ; end
  logic signed [31:0] r1 = 0;
  always @(posedge clk) begin r1[15:14] <=  e <=  ({s3, a, s3} ^  h); q1 <= r1 ; end
  wire [35:0] w2 = f[11:5];
  assign q2 = s3;
  always @(posedge clk) begin : b3 automatic logic signed [15:0] t3_0 = (g ~^  b
      ==  e[d[2:0] +: 3]) !=  2'sh1; automatic bit [5:0] t3_1 = $unsigned(a ~^   e <<  s3); t3_1 =  s3[2:2]; t3_1 ^= ~^ t3_0; q3 <= (| 9'd118 ^~  (r1 ? b :  a)) %   3 ; end
endmodule
