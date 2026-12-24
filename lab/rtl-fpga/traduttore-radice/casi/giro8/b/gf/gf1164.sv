module gf1164(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg signed [32:0] q1, output reg [63:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [10:0] x, input signed [2:0] y); reg signed [8:0] t; t = unsigned'(a)	>>  9; case (d[7:5]) 7: begin t *= h ? 32'b10100011111100011110111000010 ~^  t :  ~^ a; end -1: begin casex (c[1:0]) 2'bx?: begin t =  {PU}; t[5:3] =  ~ {12'(k[34:26])}; end 3'd2, 3: begin t -= (f /  // y + z
  16 // y + z
  <=  e)
*  (t
^~  t[a +: 1]); end default: begin t =  y <<  8 ? d[7:5] // y + z
  :  (y[2:1] ^  s3) >= 
      a; begin if (a -  (f[9] ==  k) ~^ 
      (c[1] ~^  // y + z
  32'd1158376856
      ^~  (a ~^  y))) begin t -= t -  h[19:16]; t =  | 33'b110100111101110000101110111110001 ? c[2:1] %  8 <  b :
 ! (t[s3 +: 1] /* x */ *  4'd14); end else begin t[d[1:0] +: 2] <<= s3; end end end endcase end -1: begin t[4] += (s3 !=  PU) *  f >=  (e ? x :  t); end default: begin begin begin if ({k[34:34], 8'(8'sh28 ==  8'd61)} &&  e[s3]) begin t =  k; t[0] &= x[c +: 4]; end else begin t >>>= {2{PU}}; end end begin if (8'd93) begin t =  unsigned'(x) /  2 -  (k <<<  // y + z
  6); t =  k; end end begin t[7:3] =  b ||   -  (c &&  d[a +: 1]); end end end endcase begin t =  x; begin if (b ? ~| 9'sh3d |  k[37] :  {PU, e}) begin t >>= + (| 16'shebe1 &  h); t[5:5] =  b; end else begin begin t =  9; end end end end f0 = d ===  k[39] <<  x[8:2]; endfunction
  int r0;
  always @(posedge clk) begin r0[18] <=  b; q0 <= r0 ; end
  logic signed [69:0] r1;
  always @(posedge clk) begin begin if (s3) begin begin if (g +  + g[7:7] <=  (- r0[31:31] &&  k)) begin begin if (a &&  {e, PU}) begin r1[65] <=  ~| (~^f) &&  r0[20:8] <  e; r1[5] <=  ! (a ? h[19:10] -  a :  s3); end else begin r1 <=  (32'sha802be83 ? h[a +: 2] *  g :  f) ? r0 : /* x */  {e[s3], 5'(h[22:19])}; r1[64:63] <=  (c[3:3]-  k ===  d)  /  5'd9; end end end else begin begin if (({c, 11'(c), f} ? $signed(r0) :  r0) >>>  1) begin r1[58] <=  c[2:2] >  ~ e; end else begin r1 <=  e <<<  5 <<<  7; r1[d[1:0] +: 2] <=  ~^ s3; end end r1 <=  9'(8'shb0 >>  s3 *  c); end end end else begin r1[26:14] <=  (PS || 	1'd0) -  ((e >=  k[c +: 2]) <<<  7); end end q1 <= r1 ^ d; end
  always @(posedge clk) begin : b2 automatic integer t2_0 = b; t2_0[26:25] =  (d ===  f[s3 +: 3] -  c[3:1]) >>  3; begin if ($unsigned(~^ (h ~^ 
      c))) begin t2_0[28] =
 t2_0[d[2:0] +: 3] >=  h
      |  g[c] >>  0 >=  (r0 ? t2_0
      :  d); t2_0[27:18] =   ~| g[8:8] ? a &&  $unsigned(c) :  f; end end t2_0[13:1] =  f << 	0 |  ^ // y + z
  c; t2_0[30:15] = a; q2 <= g[c] ; end
  always @(negedge clk) q3 <= {r0};
endmodule
