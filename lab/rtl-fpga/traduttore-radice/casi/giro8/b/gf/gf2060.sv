module gf2060(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [32:0] q1, output reg [3:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = '1; t += 20'(k <=  t ==  y); t[3] =  9'(^ k[37:12]); begin if ((b ? g[12:11] : k +  b) ===  b  / 
3 >   a) begin t =  y
^~  (a ? h :  f[12:8]); t =	 {h} ~^  ({h, s3, h} &&  c -  t); end else begin t[3] =  17; end end f0 = 17 <<<  t; endfunction
  function automatic [3:0] f1(input [3:0] x, input signed [7:0] y); reg [15:0] t; t = f <  (y >  (16 /* x */ &  h[3:3])); casez ({a, b}) 2'b01: begin begin if (9'(y
      %  7)) begin case (e[1:0] + 1) 3: begin t ^= y /  5'd9; t =  f; end 2: begin t =  {b}; t[15:15] =  !  (y ~^  s3) & 	{e}; end 1: begin t =  k /  5; end default: begin t[0] =  (32'sh62fb6987 <=  d[7:7]) %  2; end endcase t =  $unsigned(& b); end else begin t[c[1:0] +: 1] >>= 20'(&
      k) >>>  k; case (s3) -2: begin t[14:1] =  {1{b}}
      *  k ===  e; end default: begin t =  ((c ? 9 :  t) ==  4'b1001) <  y
      -  c; end endcase end end end 2'b10: begin t *= $signed(h[11:0]); end endcase case (s3) 3'd0: begin t ^= k; end 4'd5, 3: begin t =  (e  ? & d :  3'sh3) <  2'd3; end -3: begin t = /* x */  $unsigned('h6026dab3); end -2: begin case (c[1:0]) default: begin t *= (a !=  y) >=  g[d[3:0]]; end 3'd1, 1: begin t =  ~ (t%  2); end 3'd7, 0: begin t =  signed'(s3 >>>  1) ~^  b; t >>>= ~| y /  3 /* x */ +  & g; end 2'd2: begin begin if ({k, t[13:12]}) begin t[7:1] =  {5'(~| k[c +: 3])} ? f /  3'sd2 :  (a ===  g) >  (d
>=  t); end else begin t =  (b!=  /* x */ $signed(t)) %  3'sd2; end end end endcase end default ; endcase begin begin if (a %   4'sd5) begin t[d[1:0] +: 3] -= $signed(k); end end case (s3) -1: begin t[11:11] >>>= y[3:2]; t += & {k, 9'(h)} /  3; end 7: begin t *= d ? a ? f[d[2:0] +: 4] >  PU :  $signed(b) :  2'b10; t[6:2] &= y[7:4]; end -1: begin t =  (a &&   k) /* x */ /  5'd9 &   x[1:1]; begin if (b >>  4 ^~  (a >>  d[4:4]) /  3'sd2) begin t[11] =  & (! 2'b0); end else begin t[10:5] >>>= h ==  ~^ (~| 8'd242); t =   b; end end end 7: begin t <<<= e ? {t[13:1]} : 6 ^~  PN; end default ; endcase begin if (t // y + z
  <<  9) begin t += t; t[11:4] <<= (18 ? h /  1 :  'hd9) ^~  y[5:4]; end else begin begin if (e) begin t =  {1'(g /  1), 1'(f), d}; t =  $signed(k >  'h77c568fc); end end end end end f1 = 16'sh7cb8 ? 16'b1100010000111011 :  k; endfunction
  reg [47:0] w0; always @* begin w0 = $signed(c[2:0]); w0 =  '0; begin if (f0(33'sh4d3e23ab %  3'sd2, (d ? d :  b) >= 
      (h !=  e[7:7]))) begin w0 =  ! s3 ^  b ||  // y + z
  PN; end end end
  always @(posedge clk) q0 <= w0;
  reg [47:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PU; else r1 <=  ~| e;
  always @(posedge clk) q1 <= r1;
  reg [3:0] m2 [0:7]; always @(posedge clk) begin m2[s3] <= d === 	(g &  b) > 
16; q2 <= m2[s3] * d; end
  reg [31:0] m3 [0:7]; always @(posedge clk) begin m3[d[2:0]] <= f0(c[c[1:0]] &&  (17 ? 4'd6 // y + z
  :  a), w0
|  {11'(r1[45:45]), PS, s3[2]}); q3 <= m3[c[2:0]] >>> 1; end
endmodule
