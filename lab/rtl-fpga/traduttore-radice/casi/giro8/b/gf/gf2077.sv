module gf2077(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [0:0] q1, output reg [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input signed [2:0] y); reg signed [4:0] t; t = PS >=  /* x */ x[3:0] ? k /* x */ ~^  d ^  x[8:2] :  e; t *= $unsigned(k); casex (c[1:0]) 2'b?0: begin t >>>= '0; end 3'd5, 1: begin begin if (b) begin t =  {c, 5'(a), e}; end end t *= {s3} ==  (s3[2:0] >>  3) +  (16'sh5a26 <<  2); end 2'bx1: begin begin if ('h0 /* x */ ? 8'd64 ? e >>  d :  c[3:1] :  d >>  3) begin t =  a; begin if ({PU}) begin t =  1 <<<  0; t[1:1] >>= b %  5 !=  d[7:7]; end else begin t =
 a /  16
      +  (y &  y) <<<  x; end end end end t <<= b
>=  (x~^  g); end 2'b?0: begin t[3:2] =  g[15:14] >>>  2; begin if (h[26:11] ~^  (g ? y :  y[1:0]) ? b :  {7'(PN), g[8:7], PS} |  {f[7:3]}) begin t =  ~| 2; begin if (c[2] ^~  PN |  + '1) begin t =  $signed(x); t[4:4] =  t %  4 >>>  5; end end end end end default: begin begin t += (b ? a :  b >=  k[22:15]) <  t[4:2]; begin if (byte'(8'sh95) -  a <<<  (e <<<  h <<< 	8)) begin t =  {d[6:6], 1'(9'(b) >  (6 ~^ 
h)), y}; t =  unsigned'(b) ? ! g  ||  e :  y; end else begin t[0] =  $signed(s3 >=  c); end end end t =  (b ? f :  & h[29:23]) -  (y <=  h); end endcase if (^  (g /  4)) return a >=  a <<  'h42ff6a67; return t; endfunction
  reg [3:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 0; else r0 <=  - 2'sh1 ? h? &	k :  a
:  d[d[2:0] +: 3];
  always @(posedge clk) q0 <= r0;
  always @(negedge clk) q1 <= ~ $unsigned($unsigned(1'd0));
  reg [15:0] w2; always @(*) begin w2 = c[3:2] ~^  (18 |  /* x */ g); casez (s3) 3'd2: begin w2 =  | r0[1:0]; end 3'b101: begin w2 *= r0 /  1 /  5 ===  /* x */ w2; end 3'b?1?: begin w2 =  w2[12:12] +  c; begin w2 *= ((k ? b	:  h) ? c /* x */ +  c[c[1:0]] :  d // y + z
  ~^   f) &&  s3; w2 =  {PS, PS}; casex ({a, b}) 3'd2, 2: begin w2[7] <<= e % 	5 /* x */ ^~  (c ? a >>> 2	:  'h0); w2 =  b <=  g; end 2'b?x: begin w2 =  r0[3:2] |  (9'd394 |  s3) ||  a; end default: begin w2[3] ^= f; end endcase end end default ; endcase w2[2] =  h[19]; end
  always @(posedge clk) q2 <= w2;
  reg signed [15:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[c[2:0]][7:0] <= $unsigned(^ (s3 <  k[33:32])); if (b) m3[c[2:0]][15:8] <= b <=  (g &&  e[6:5] ===  5'shf); end q3 <= m3[s3] ; end
endmodule
