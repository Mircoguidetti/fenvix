module gf1182_c2 #(parameter N = 2, parameter signed [5:0] K = 1) (input clk, input signed [3:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = K + y;
endmodule
module gf1182(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [7:0] q1, output [23:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input [2:0] y); reg signed [4:0] t; t = 16'b1100000100110 %  4; t =  $signed(g); f0 = y  / 	1; endfunction
  function automatic [3:0] f1(input [3:0] x, input signed [2:0] y); reg signed [4:0] t; t = $signed(! (10	===  a)); t =  k[30:21]; begin if ({b, b}) begin casez (e[1:0] + 1) 3: begin case (c[1:0]) 3: begin t =  a; t =  s3[1] %  8 ? $signed(d[3:1]) :  t ? $unsigned(t) :  s3 >>  3; end -1: begin t =  t5'(- a); t =  c -  (32'b111000011111110001111100001010 ===  s3); end -2: begin t &= ~ y; end 6: begin t[1] ^= & 4'd6; t =  {g[9:8]}; end endcase t =  e[7:4]; end endcase begin begin if (d) begin t <<<= {PS, k, d}; t =  $unsigned(b); end else begin t[3:2] =  $signed(g ===  k); end end begin if (~| $unsigned(k[12:2] ===  f[s3 +: 1])) begin t =  f; end end end end else begin casex (s3) default: begin t =  byte'(32'b11111000001010010010110110010001 ~^  d) |   {3{s3}}; t =  b; end 3'b0?0: begin begin if ({a, 11'((h ? s3
      :  9'd505) ^  y[1:0] /  8)}) begin t[3] =  b <<  7; end else begin t =  ((k ? t : x[1:0]) <<<  3)+  ($signed(t) ^  h); t >>>= e >>  x[1:1] &&  (e ^  4'b10) <<<  t; end end t[3] = /* x */  d >>>  5 /* x */ <=  |
      t[1:0]; end endcase begin begin if (~ $unsigned(k) !=  {x} >>>  3) begin t[4:4] -= t[4] // y + z
  ? b :  $signed(e /  8); end else begin t = {b, k}; end end begin if (s3 + $unsigned(~& x)) begin t >>= ~^ a /  4 ==  (PI ? a :  0 |  'h740eb2fa); end else begin t =  h <<<  8; end end end end end f1 = c; endfunction
  always @(posedge clk) begin : b0 automatic logic [6:0] t0_0 = k[s3 +: 4]
*  // y + z
  (g <<  /* x */ 8) ? {4{c}} :  b; automatic logic signed [7:0] t0_1 = int'(h[10:8] &&  e[6:6]) &&  f	>  (k[39:39] ==  // y + z
  h); automatic bit signed [9:0] t0_2 = s3 ? e :  g; t0_2 = d[7:1]; case (c) -3: begin t0_1 <<<= ^ d <<  /* x */ 5; end -1: begin t0_0 =  (g
      ~^  f) !=  (t0_1 && 
      c); end 5: begin begin if (~^ 1'd1 ? 16 :  h
      %  2) begin t0_2[8] =  '1; end else begin t0_0[3:0] =  h ===  t0_2 -  (t0_1 -  t0_2); t0_0[6] = g !=  ~^ c; end end end endcase begin if (e ? {h, t0_1[s3], 3'(g)} // y + z
  ? t0_0 :  b ? t0_1[5] :  h :  t0_0 /* x */ <=  {a, 3'(b)}) begin t0_1 <<= 20 ^~  13 ~^  h>> 	7 &&  d[5:3] + 	$unsigned(d); end end q0 <= s3 ==  t0_1 -  9'sh10b ? ~& e /  3 :  PN %  5 ; end
  reg signed [7:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else begin if ({PS, 12'({c})}) begin case (c) 4'd0: begin r1[2:1] <=  a &&  0; r1[2:1] <=  (d ==  c) >=  f0(k[37:23], g /  7); end default ; endcase r1 <=  signed'(d
>=  h); end end
  always @(posedge clk) q1 <= r1;
  wire [15:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1182_c2 #(27) u2 (clk, k, b||  (g[12:4]+  // y + z
  a ? f[7:6] :  h[8]), z2, v2);
  reg [7:0] m3 [0:7]; always @(posedge clk) begin if (a ===  k &&  e) m3[c[2:0]] <= (13 ^  c ? h // y + z
  +  a
:  r1 ? d[2] :  a) ? $unsigned(PN) :  f; q3 <= m3[h[2:0]] * d; end
endmodule
