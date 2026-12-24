module gf1142(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [12:0] q1, output reg [63:0] q2, output [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [7:0] x, input signed [7:0] y); reg signed [8:0] t; t = a // y + z
  &&  a&&  (d ? y[7] :  '1) /* x */ <<< 3; begin t[0] <<<= a; t =  x &  x; end casex (c) 4'b00?1: begin begin if (t5'(b ^~  d) <<<  (y ? 4'(h) :  x ~^   h[18])) begin begin t[3] <<= t |  'h3b8297c1 &  a ? 1 :  $unsigned(a); t =  d ? s3 :
       h[19]; t[d[1:0] +: 3] >>>= (d
>=  h[26:21]) // y + z
  >>>  (e ===  k ||  b <=  c); end end end t[c[1:0] +: 4] -= s3 <<  5; end default: begin begin casez (c)  6: begin t =  b >>  5; t =  ~& (9'sh50 <<<  5
<= 
      {1{PU}}); end 4'b0101: begin t =  ~& a; t[c[1:0] +: 4] =  33'd2292984670 <=  PU; end endcase begin if (~& x /* x */ ===  $unsigned(- s3)) begin t = // y + z
   g; end end end end endcase t =  (h ^  b) %  5 !=  +  y; f0 = $unsigned((k >= 	s3[2]) <<<  2); endfunction
  byte r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PU; else r0 <=  {k};
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic logic [7:0] t1_0 = {6'(k |  b), PS, g}; t1_0 >>= 4'(g[7] -  (4'shd >=  /* x */ g[6])); t1_0 -= ({a} ~^  a %  16) !=  k; begin if (byte'(t1_0) +  (f <  c) ? $unsigned(k) :   k <=  h) begin t1_0[6:3] =  - (PI %  // y + z
  1); casez (c) 4'b1??1: begin begin t1_0 =  unsigned'(8'sha3 ^~  a) ^  // y + z
  (f ? h :  s3) // y + z
  >=  $signed(s3); t1_0[6:6] |= b; end end default: begin t1_0[7:7] =  ~& e &  c[3]; end endcase end end t1_0[1] =  e; q1 <= (h[30:29] ===  6 ? t1_0 *  f :  s3) >> 0 ; end
  reg [31:0] w2; always_comb begin w2 = k; w2[14] = /* x */  (g[d[3:0]] ||  e)
      &&  'h6; w2 |= (k <<  2 ? s3 :  g) ? 3'd2 >>  c[3:0] ^~  r0[s3 +: 1] &  s3[1] :  k[15:1] <  g[d[3:0]] ? k :  c; end
  always @(posedge clk) q2 <= w2;
  wire [35:0] w3 = -
{r0, w2[13]} ^~  8;
  assign q3 = ^ (~ 'h6 - 
      k);
endmodule
