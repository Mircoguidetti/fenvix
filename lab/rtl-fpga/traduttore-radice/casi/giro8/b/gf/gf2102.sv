module gf2102_c3 #(parameter N = 8, parameter signed [5:0] K = -16) (input clk, input [3:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x + y; assign v = ~y;
endmodule
module gf2102(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [31:0] q1, output reg signed [31:0] q2, output [6:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [3:0] x, input signed [7:0] y); reg [15:0] t; t = (d == a ^~  c[2:1]) +  e[a +: 4]; t[7] |= b >  (b ||  d[7:7]) ^  h; t =  g ||  t ? ~& b>>  4 : /* x */  $unsigned(a) *  (c >= 
      e); f0 = $signed(3'sh6); endfunction
  function automatic [9:0] f1(input signed [7:0] x, input signed [2:0] y); reg [15:0] t; t = x[4:3] << 
      (e  >=  (k >  s3)); t[4:2] += (a &  h[13]) +  (~ k <<<  3); f1 = $signed(d) ? (s3 ? s3 :  b) &  h /  3 :  (y |  c[3:3]) <<<  5; endfunction
  logic [30:0] w0; always @(*) begin w0 = g; w0 =  (w0[20] ~^  3'd3) ===  (e >>  5 ==  k); end
  always @(posedge clk) q0 <= w0;
  logic [47:0] r1;
  always @(posedge clk) begin r1 <=  b ? d :  h >>>  2
>=  5'd20; q1 <= r1 ^ d; end
  reg signed [7:0] r2 = 1;
  always @(posedge clk) begin begin if (~ ((e ^  // y + z
  c)
<  (a >  // y + z
  'h3))) begin begin if (r1 &  h) begin casez (c[1:0]) 3'd1, 0: begin r2 <=  r1 ~^   1 |  {1{PS}} <= 
      a; end -1: begin r2 <=  ~ f; r2 <=  g[13:13] >  (! h[s3 +: 4] |  a); end endcase begin if (| 15) begin r2[7:7] <=  (~| h /* x */ &  r1[11:4]) >>>  8; end else begin r2[6:5] <=  h[c +: 2]; end end end else begin casex (c[1:0]) 7: begin r2 <=  (s3 ? w0 :  8'shff)
      <<  3; r2[7:6] <=  ((4'b1110 >=  32'b1100101000101011100001100111000) >>>  4) *  /* x */ b; end 2'b0?: begin r2 <=  e -  (h[d[2:0] +: 1] <<  4) -  f1(| s3, g); end 2'bx0: begin r2 <=  s3 ^~ 
d; r2 <=  f[12:12] ? d :  f[11:10]; end endcase case (e[1:0] + 1) 2: begin r2 <=  g ? {g}  :  e[3]; r2[5:0] <=  unsigned'(d[5] >>  9) +  (2'sh2 ===  h[d[4:0]]); end 3: begin r2 <=  w0 >  ^ /* x */ f; end 4: begin r2 <=  unsigned'(s3 ^~  e); end endcase end end r2 <=  ((w0 ? 32'd2713391885 :  r1) ^ 
g) <=  - a; end else begin r2[7:6] <=  (k-  (w0[9] ? g[11:10] :  f)) %  3'sd2; end end q2 <= r2 ; end
  wire [3:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf2102_c3 #(.K(16'd23507)) u3 (clk, $signed(b), k[d[2:0] +: 4] /  16, z3, v3);
endmodule
