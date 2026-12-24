module gf1099(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output [3:0] q1, output reg [31:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [7:0] x, input signed [2:0] y); reg signed [15:0] t; t = ({h[14:6], c} ~^  t) /  4'sd5; t = 'h6 ==  k[s3 +: 4] >>>  4 ^~ 	(e ~^  d) <=  /* x */ g[0]; t =  (g &&   PS ? c :  k) ==  x[3:3]; f0 = {b, 5'(a), PS}; endfunction
  reg signed [30:0] w0; always @* begin w0 = ~^ b *  f0(e >>  3, a); begin if ((k
      ^  w0 <  f) >>  k) begin begin if (((g ||  k)	^  a) >>>  9) begin w0 >>= b >>  5; end end w0 = d[5] <<<  3; end else begin w0[26:19] =  (b ? h :  g[13]) <  (c >=  k) &&  w0; end end begin if (h[d[2:0] +: 2]) begin w0 =  f[11] ? a |  (w0 ? a :  g) :  a; w0 <<= b; end else begin w0 =  & (k[d[2:0] +: 4] * 
      d ~^  5'd29); end end end
  always @(posedge clk) q0 <= w0;
  wire signed [2:0] w1 = {c, 10'(d[4])} <  g;
  assign q1 = ~& (9'sh176 +  (d ? s3  :  w0));
  integer r2;
  always @(posedge clk) begin case (e[1:0] + 1) default: begin begin begin if (byte'(s3[1:0])) begin r2 <=  k; end end end end 2: begin r2 <=  e|  h; end 1: begin begin if (b ? b ? int'(h) :  ~ s3[2:2] :  {f[2]}) begin r2 <=  w1 >=  ((w0 ||  w0) !=  (a &  d[6:4])); r2[13] <=
       4'd4 ||  $signed(f[8] & 
      s3); end else begin casez (d[7:5])  3'b010: begin r2[22:12] <=  $unsigned(d); r2 <=  $signed(k[c +: 1]) +  h; end 3'b111: begin r2[27:21] <=  w1; r2[31:12] <=  ^ g[10:9]; end endcase end end begin if (c <  a) begin r2 <=  {s3}; end else begin begin r2 <=   ~
a &  (d &  f); r2 <=  ^	b; r2 <=  ~& {w1}; end end end end 1: begin r2 <=  byte'(c[3:3]); end 4: begin begin if (| (w0 ^  h[16])) begin begin if (g[10:8] *  // y + z
  ((f /* x */ ==  h[18:0]) >>>  4)) begin r2 <=  d; r2[30] <= /* x */  c ~^ a; end end begin r2 <=  $signed(g[7] ~^  d) !=  $signed(e[6:6]); r2 <=  g <<<  7; r2 <=  c; end end else begin begin if (+ (w1[2] <<  4)) begin r2[c[1:0] +: 2] <=  (g ^~  g	? k /  8:  h *  32'shead10456) >=  b; r2[24:19] <=  {b, w0} ~^  (a >>  '1 |  w1); end else begin r2[7:0] <=  (b <  k ~^  PI <=  // y + z
  c) !=  /* x */ a; r2[29:29] <=  f0(c |  c, d[1] ^  (w1  &&  c)); end end end end end endcase q2 <= r2 + 1; end
  always @(negedge clk) q3 <= e;
endmodule
