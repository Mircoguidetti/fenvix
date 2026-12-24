module gf1050(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg signed [32:0] q1, output reg [3:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [6:0] t0_0 = (f !=  f %  5) %  1; t0_0 ^= ((f ||  g) <  7) %  4'sd5; t0_0 =  a; begin begin if (g[9]) begin t0_0 *= k[18]; end else begin begin if ((k ==  (a ===  4)) /  7) begin t0_0[6:6] =  $unsigned($unsigned(b >>> 6)); end else begin t0_0 =  b ~^ 
e[d[7:5]] !=  /* x */ f; end end end end t0_0[2:2] =  k[34:32] >>>  8; t0_0 += $unsigned(t0_0); end q0 <= t0_0 ? d[4]
      :  a ; end
  byte unsigned w1; always @(*) begin w1 = {3{PU}} ~^  (PN &  e) %  8; case (e[1:0] + 1) 2: begin casez (s3) 3'b0?0: begin case (c[1:0]) default: begin w1 <<= (f[10:7] &  e[7])	!=  (! g[11] // y + z
  |  s3); w1 =  b +  k; end -3: begin w1[c[1:0] +: 3] =  (4'(g) &&  b ^  d[7:3]) !=  ({8'(e)} /* x */ ||  d); w1 =  a /  1; end endcase end default ; endcase end 4: begin casex ({a, b}) 2'b1?: begin w1[7:6] |= (d !=  b^~  (32'd210680328 ? g :  f)) *  (s3 /  3); casez (s3) default: begin w1[7:7] =  s3; w1 = // y + z
   b +  9'b110010101 === 
      {PU, f} ~^  (h ? g[10:9] + 
s3 :  k[37:27]); end 3'b??1: begin w1 =  ((PN ? s3 :  18) &  g) ===  (4'(e[s3]) &  d[s3 +: 1]); w1[c[1:0] +: 4] >>>= {2'(f)}; end -3: begin w1[3] >>= d ~^ 
~|  (a !=  33'sh48f15976); w1[d[1:0] +: 4] =  k[20] >>>  4'she; end endcase end 2'b11: begin w1[7:6] *= (h[23:0] |  w1[s3]) !=  (d[d[7:5]] | b ==  k); begin if (20'(c &  e[a +: 3]) &&  (d[s3 +: 2] ? a :  k) !=  e[6:4]) begin w1[7:4] ^= {a, c[2:0]}; end end end 2'd0: begin begin if ($signed(e)) begin w1 += k; end else begin w1 >>= d >>  3; w1[4:2] ^= a; end end casez (c[1:0]) 2'b?0: begin w1[c[1:0] +: 1] =
 (k ? g[c] :  d) ~^  (a |  16 ? f[c +: 1]	:	 & s3); w1 &= $signed($signed(w1 ^  w1)); end 2'b1?: begin w1[6:5] =  h ? 4'(w1[4:3]) :  b; end 2'b11: begin w1 =  (a &  c) /  2 ||  a *  d[s3 +: 4] // y + z
  ==  8; end 2'd0: begin w1[6:6] =  g[7:6]; end default: begin w1 =  (e[d[7:5]] ? a ? d[0:0] :   6 :  9'd494) &&  // y + z
  f; w1[7:6] ^= (32'sh66d82f5e
      ===  s3[0]) -  w1 <  h +  s3 -  k; end endcase end default: begin case (e[1:0] + 1) default: begin w1[7:7] =  11 &  (g >>>  4) -  ('h1edbb92e
      <<  /* x */ 0); w1[5:5] =  k ? unsigned'(f[12:12]) :	 d[5]<  c /* x */ ==  k; end 3: begin w1[7:5] |= {2{9'(h)}}; w1 *= (~ k |  a) ==   2; end 1: begin w1 = // y + z
   (h ? 17 :  f) /* x */ ===  ! (s3[2:2] ? c :
 d); end 4: begin w1 =  s3[2:2] >=  (c[2] &  + /* x */ d[c +: 4]); w1[7] =	 {h, w1[6:5], f}; end endcase end endcase begin if (s3[1:1]) begin case (s3) 4'd3, 3: begin w1 =
       k[38:13]; end 3'd3: begin w1[0] -= k *  g ^  k; end 4'd12, 3: begin w1[6] =  s3 <=  {f[c +: 3], 7'(g)} <=  '0; w1 =  &14; end 3'd6: begin w1 =  b; w1[6] =  $unsigned(b) ==  '1; end default: begin w1 =  s3[2:1] >>>  9	|  $signed('h60 <<<  4); w1 &= k; end endcase end else begin begin w1[d[1:0] +: 4] =  g !=  ~& s3 ^  (8'd215 &&  g); w1 =  32'shd7920c57 <  (k &  b) <<<  9; end w1 =  {h, d[6:1]}; end end end 4: begin begin if (b) begin w1 -= (a ? c[3] :  8) % 5 >>  b; end else begin begin if (- PS) begin w1[7:6] += ~&f; end else begin w1 <<= $signed(a) /* x */ ~^  a ? k :  g; end end end end w1 =
 k +  9'(3'd4 ||  g); end default: begin w1 >>>= w1; end endcase end
  always @(posedge clk) q1 <= w1;
  reg signed [15:0] m2 [0:7]; always @(posedge clk) begin if (- a  >=  h[8:7] ~^ $signed(w1 >>>  3)) m2[s3] <= s3; q2 <= m2[s3] ; end
  always @(posedge clk) begin : b3 automatic byte t3_0 = ! b <  h[23:23]	===  & c; automatic integer t3_1 = | (h &  b) +  0; t3_0[d[1:0] +: 2] =  unsigned'(s3 ? f :  s3) %  5'd9; t3_1 =  (c[3:3] ? 9'b11000000 // y + z
  :  PI) *  e ? w1 :  f[d[2:0] +: 1]; t3_1 += {d, t3_1, c}; t3_0 =  ~| g; q3 <= a ; end
endmodule
