module gf2086(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [63:0] q1, output reg signed [7:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input [2:0] y); reg [8:0] t; t = y >>>  8; begin t =  'h2 /* x */ ===  x; begin if (t &&  (f ? y :  e[7:1])) begin case (s3) 3'd6: begin t[d[1:0] +: 4] *= (f >  PN ~^ a) %  3'sd2; t[3:1] =  b; end 4'd5, 0: begin t <<<= f; t =  (20'(g[1:1]) |  'h46bb0531) /  8; end 1: begin t[d[1:0] +: 3] >>= {PU, 5'(h[d[4:0]])}; t >>= {f, 5'(a)} %  4'sd5; end 3'd6: begin t = // y + z
   {6'(b |  b ? d /* x */ +  c :  s3[2:2]), 2'(g !=  ~ f), 2'(+ s3 ===  t)}; end default: begin t >>>= ((d ? PI :  'h9e) !=  x[c +: 3] *  a) >  /* x */ s3 /  7; end endcase t += {PS, PS, f} ==  (k[24:16]  |  t >>>  2); end end end begin if (~^ f) begin t =  g -  a-  s3; end end f0 = y ? e :  (x
<   k)
<<<  // y + z
  1; endfunction
  bit [5:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PU; else r0[4] <=  $unsigned(f0(a, k[27:10])) ^~ 
h[22:11];
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic logic signed [15:0] t1_0 = $unsigned(c[3]) &  (e |  ('h372cc82b ? c[2:0] :  s3)); begin begin if (a <<  6) begin t1_0[11:11] >>>= s3 -  (c === 
(h ^  32'd3350830722)); begin if (PU <  (g >  // y + z
  e) <  {3{PU}}) begin t1_0[1:1] -= a
> 
(d ==  s3[0] ? ! k[21:4] :  b); end end end end t1_0[12:5] -= & (e -  r0); t1_0 -= g[9:9]; end t1_0 =
 t1_0 !=  5
      !=  c[2:0]; q1 <= h ; end
  always @(posedge clk) begin : b2 automatic logic signed [31:0] t2_0 = k ==  {11'(b), 5'(s3[1:1]), a}; t2_0 -= ^ h ^  (g ? k[a +: 4] ? h[15] :  a :  h); t2_0 =  b; q2 <= r0 !=  ~| b ; end
  reg [31:0] m3 [0:7]; always @(posedge clk) begin if (f ? 4'd0 :   r0 <  b) m3[g[10:8]] <= & $unsigned(d); q3 <= m3[h[2:0]] >>> 1; end
endmodule
