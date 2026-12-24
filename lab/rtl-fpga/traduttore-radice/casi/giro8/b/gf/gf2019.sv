module gf2019(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg signed [12:0] q1, output reg signed [31:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input [2:0] y); reg [15:0] t; t = {f, PU} <  e<<<  d; begin if (t[c]) begin t =  c	>>  2 ^  d[3:3]; end end begin if (~&	(b ? 9'sh103 -  e :  k)) begin t <<<= c[1:0] |  t[6]; end else begin casez (s3) -1: begin t >>= (h >  a <  f) <<<  6; t =  {PU}; end endcase end end f0 = e ||  /* x */ k; endfunction
  logic signed [0:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 3; else r0 <=  k;
  always @(posedge clk) q0 <= r0;
  reg signed [2:0] r1 = 1;
  always @(posedge clk) begin r1 <=  c[c[1:0]]; q1 <= r1 ; end
  logic [15:0] r2;
  always @(posedge clk) begin begin r2 <=  c; end q2 <= r2 ^ d; end
  logic [15:0] w3; always @* begin w3 = - {g, r0} ? f0(d[0:0] +  f[c +: 4], a) : r2 <=  (e >  r1); begin case (e[1:0] + 1) 0: begin begin if (f0('h3050bbe8, d[7:1]) ? ~| k[25:21] : /* x */  r1) begin w3 =  h; end else begin w3 = f0({f, r0}, d ? 3'd2 :  a) -  & r1; end end end default: begin casez (c) 4'b????: begin w3[13] =  g ===  {w3, 5'(b)}; w3 ^= ~^ (w3[c] ? g[a +: 1] :  32'd1952109031%  3'sd2); end 4'b1?11: begin w3 = /* x */  r2; end 5'd14, 3: begin w3[14:0] =  + (d &&  & 'h4); w3 =  ^ f[9:5]; end default ; endcase w3 |= c; end endcase end begin if (f ? k :  c[3] |  {4{w3}}) begin w3 <<<= d; end else begin begin if (k[c +: 1]  *  d) begin w3[15:7] <<<= $unsigned(s3 >> 
2) ? b <<  d <<<  0 :  s3[2:0]; begin w3[12] |= a |  {f, 12'(w3[15:15] <<<  8)}; end end else begin begin if (e) begin w3 =  signed'(r0); end else begin w3[15:15] >>>= b; end end begin if ((g ||  32'b10010011011111010110011001000110) *  - /* x */ PN -  {3{c}}) begin w3 =  b <<  9; w3 = // y + z
   ($signed(g) ? f /* x */ : /* x */  16'd51788) ^ (f ? 4 >>  2 :  33'b1101000100011000111100001110000); end else begin w3[1] =  h +  r2; w3 =
       f0(- r0  <=  (h^  r2[14:12]), b
      <<  1 !=  s3); end end end end begin w3 =  &  r0; end end end end
  always @(posedge clk) q3 <= w3;
endmodule
