module gf2051(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg [7:0] q1, output reg [63:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input signed [2:0] y); reg signed [8:0] t; t = c >=  'he0<<  2; t =  (b &  h[c +: 2]) -  h <  (3'd4 >>>  /* x */ 1 ? g :  '0); begin if (5'b11100 >=  (e[d[7:5]] ~^  k[2]) ^  (k ? b :	 g[d[2:0] +: 1]) >>  t[1:1]) begin casez (d[7:5]) default: begin begin if (d[d[2:0] +: 2]) begin t =  & (y *  g) &  t[6]; t[d[1:0] +: 2] =  g %  2 *  /* x */ (h[d[4:0]] ? 3'b11  :  {9'(g)}); end end begin t <<<= t <<<  4 &&  $unsigned(5'sh1e); t &= s3 &&  h
      <<  (c <<<  /* x */ 2); t <<= - {d[0], b, PU}; end end 3'b0?0: begin t =  (y[2:2] <=  y  ? x : // y + z
   ! d) &&  {s3, PS, PS} <<<  3; t[5:2] =  x[3:0] ||  2; end 3'b111: begin case (c[1:0]) 3'd0, 3: begin t[8] =  b ~^  k &&  (d? x :
 a) ? $unsigned(x) :  {6'(s3), g, b}; end 3'd1, 0: begin t[5:5] >>>= (6 >  10  &  y >  h[s3 +: 2]) <=  a >>  h; t =  $unsigned(x); end 3'd2, 1: begin t =  {PU, h}; t[0] =  k[13:13] >>>  1; end endcase t >>>= h <<  b ? k[39:30] :  {PU, y} ^  t; end 3'b0?1: begin t |= y[2:2]; end 4'd0, 0: begin t =  k &  y; t[3] =  (d |  9'b101011110) *  ~& h; end endcase t[c[1:0] +: 3] =  d  ? y[2:2] >=  g == 
k /  5'd9 : ~ $unsigned(h); end else begin case (e[1:0] + 1) default ; 0: begin case (s3) -2: begin t[8:8] =
       b &  | (f*  a); t =  f[9:6]; end 4'd2, 2: begin t[6:6] =  a; end 4'd5, 0: begin t ^= (d ~^  d) -  /* x */ y && 
PU /* x */ ^  t; t[7:7] = // y + z
   {k[37:36], s3}; end default ; endcase t =  a +  d[d[7:5]]	|  a; end endcase end end f0 = k ^~  {2'($signed(d)), 3'(a &&  g), 1'(k)}; endfunction
  shortint r0 = 0;
  always @(posedge clk) begin r0[11:5] <=  4 &  g; q0 <= r0 ^ d; end
  always @(negedge clk) q1 <= h[g[4:0]] &&  s3;
  reg [3:0] r2;
  always @(posedge clk) begin begin if (b &  (h[d[2:0] +: 4] ||  // y + z
  c >=  16'd54835)) begin begin if (9'(s3  ||  PI) &&  d /* x */ >>  h <<<  (h >>>  a)) begin casez (s3) 3'd4: begin r2[3] <=  '0; r2[0] <=  f; end default: begin r2 <=  (f ^~  d) ==  ! d; end endcase end end end else begin r2[3:1] <=  int'(a |  e); end end q2 <= r2 ; end
  reg [3:0] m3 [0:7]; always @(posedge clk) begin m3[c[2:0]][1:0] <= $signed(k[37:32] >= r0 ^~  d); q3 <= m3[h[2:0]] + e; end
endmodule
