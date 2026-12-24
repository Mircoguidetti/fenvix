module gf2119_c2 #(parameter N = 9, parameter signed [5:0] K = -1) (input clk, input signed [8:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = x % 5;
endmodule
module gf2119(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg signed [32:0] q1, output [15:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [7:0] x, input signed [7:0] y); reg [8:0] t; t = t[1:1]; t &= {PU} !=  + g; f0 = $signed(h[d[2:0] +: 3]); endfunction
  function automatic [7:0] f1(input [7:0] x, input [2:0] y); reg signed [4:0] t; t = a >=  /* x */ (e === g); begin t =  h
|  g; end case (c) default: begin begin if (h <=  g[11]) begin t =  (g ^  10 ? t :  & e[a +: 4])  *  ((t ~^  t) *  x[6:6]); casex (c) 4'b?1?1: begin t |= y ? x : $signed({k, c, PU}); end 4'b0010: begin t[4:4] <<= 4 /* x */ >>  (h[24:20] << 
      1) // y + z
  ? k ^  8 :  d[c[2:0]]; end 4'b111x: begin t[4:0] -= ~& {PS}; end 4'b?0?1: begin t |= h[g[4:0]] >  d >>  3; end default ; endcase end else begin case (d[7:5])  -3: begin t =  ~& (! (d ~^  t)); t[3] >>>= ~& ($signed(h) &  g); end 0: begin t[3] =  (y[2:2]
      |  e <<<  e) +  9; t >>>= (d <<<  5) %  3'sd2; end -2: begin t =  {h} &&  f[a +: 3] ~^  (33'sh1f0f39b38 |  15); t += e[c[2:0]]; end 3'd5: begin t =  - b ||  e[6:4] %  7 ? b
|  b
      -  s3[2:2] :  d <  y; t &= h ==  c *  e ? h[20:11] /* x */ :  d -  k; end endcase end end end 4'd12: begin t =  $signed(k ? k :  c /  16); begin if (unsigned'(d)
      <<<  0) begin t[0:0] =	 a; case (e[1:0] + 1) 3: begin t <<<= + a; t[2:2] -= (t &  ^ a) // y + z
  <=  (9'd191 <=  g[15:8]) -  'h7 %  8; end 4: begin t =  a + 
((5'shc |  h) <=  h[g[4:0]]); end endcase end else begin case (e[1:0] + 1) 0: begin t[0] =  f<  s3 &  s3	&  x; end 3: begin t -= 13  ? b? y[2:2] :  s3[2:2] + 
k :
 b !=   f; t =  e; end 1: begin t[3:2] =  x ? t[3:0] *  (a %  2) :  32'd3951240221; end default: begin t =  $signed(16'sh3c2c ===  a) >= 
      b; t *= k -  b == 	h >>  7; end endcase end end end 4'd0: begin t += (h ? t :  g[13:12] &&  // y + z
  e)	*  (s3[1:0] <= 	t ==  h[28:13]); case (c) 1: begin t -= (a |  k) <= 	(t ? y :  g); t =  f[s3 +: 2] >>  b; end 5'd13, 1: begin t[2] =  t; t[4:4] =  x[7:7] ^  e; end 4'd9: begin casex (d[7:5]) 3'b00x: begin t ^= (f ? {d, 9'(a), e} :  x)  &&  b; t =  15; end 3'b1?0: begin t += x<<  1 <<<  g[11:2] <=  8'd212 <<<  f <<<  0; end endcase t <<<= h[s3 +: 1]; end 4'd9: begin t[4:4] *= y; case (c) -2: begin t[0] =  PS; end 4'd5: begin t =  t5'(8'sheb ===  t); t =  (k[36]>  2'd3 ||  x) *  s3; end default: begin t[0] >>= y; end endcase end default: begin begin if (~ (d ? a :  d[a +: 2])
      <  (h >>>  8 >=  b)) begin t[3] =  ^ s3; t =  ~& (c >  e *  d[c[2:0]]); end else begin t |= x[4:1]; end end t =  t <  a ~^  ^ 2'b1; end endcase end endcase if (~ (e &&  f)) return t
&&  $unsigned(e); return t; endfunction
  always @(negedge clk) q0 <= {4{c}};
  logic [15:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 7; else casez (c) 4'b11?1: begin begin r1 <=  e; r1 <=  & d; r1[10:5] <=  c; end r1 <=
       c; end endcase
  always @(posedge clk) q1 <= r1;
  wire [7:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf2119_c2 #(.K(2'sh1)) u2 (clk, r1 === 
f, 33'sh1687c869 +  (a ^  a) %   5, z2, v2);
  always @(negedge clk) q3 <= ~| (32'd2654123610 ||  h);
endmodule
