module gf2081(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg signed [63:0] q1, output reg [63:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [7:0] x, input signed [2:0] y); reg signed [8:0] t; t = $unsigned($unsigned(a ^~  h)); case (s3) -3: begin t =  k >>  k[d[2:0] +: 1]
%  5'd9; end 3'd6: begin t =  a; t += b||  (4'd3	? s3[2:1] /* x */ : y[1:0]) >=  /* x */ $unsigned(8'd194); end default ; endcase begin if (| x &&  & (h[31:24] ==  a)) begin t >>= f[12:10]; end end f0 = h[23:19]; endfunction
  bit [5:0] r0;
  always @(posedge clk) begin begin if (int'(a) ? k :  k) begin r0 <=  $unsigned(c); end end q0 <= r0 + 1; end
  always @(posedge clk) begin : b1 automatic t5 t1_0 = ({h[g[4:0]], r0[3:2]} // y + z
  ===  s3) <<< 
g /  // y + z
  4; begin if (t1_0 >>>  t1_0) begin t1_0 =
       s3; end end t1_0 =  '0 >>>  2; t1_0[2] ^= f0(e, b); q1 <= $signed(c +  k[39:39]) ; end
  always @(posedge clk) begin : b2 automatic logic signed [3:0] t2_0 = h; automatic logic signed [6:0] t2_1 = - (d <=  + k); automatic logic [2:0] t2_2 = $signed(a ? 0 >>>  4	:  c); t2_0[1:1] ^= 20'(| d[7:7]); t2_0 =  + (! (+ a)); q2 <= e // y + z
  ? ~ c >>>  {11'(g), c[1:0], t2_0} :  4'b1100 ; end
  reg [7:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 0; else begin if (r0[5:2] -  (g ? s3 -  2 :   s3[2] ? 9'd261 :  a)) begin case (c[1:0]) 4: begin r3 <=  $unsigned(f); end 3'd3, 1: begin begin r3 <=  s3; r3 <=  r0 &  s3 >>>  2; r3 <=  (e[d[2:0] +: 3] ^~  d[c +: 3] ? b /  5 :  h[d[2:0] +: 3] ||  f[7:1]) ===   e +  (8 >> 
      1); end r3 <=  + ($signed(a) > 	e); end 3'd6, 1: begin case (d[7:5]) 3'd6: begin r3[7:5] <=  {a, r0}; end default: begin r3 <=  {PS, b, 2'(k[34:25])}; r3 <=  (unsigned'(g[d[2:0] +: 3]) ~^  g) -  e; end endcase r3[6:5] <=  8'she9; end 3'd7, 0: begin casez (d[7:5]) 3'd5: begin r3 <=
       ~ (s3 ^~  k[6:1]); end default ; endcase r3 <=
       ~^
(k[28:26] <=   16'd46764 >=  (k[33:22] ~^  s3[2:2])); end default: begin r3 <=  r0 >>>  {f}; end endcase end end
  always @(posedge clk) q3 <= r3;
endmodule
