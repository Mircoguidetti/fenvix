module gf1107_c1 #(parameter N = 6, parameter signed [5:0] K = -8) (input clk, input signed [32:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = x % 5;
endmodule
module gf1107(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output [15:0] q1, output reg [3:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input signed [2:0] y); reg [8:0] t; t = c[1] &  (x &  s3) *  t; t[d[1:0] +: 4] =	 {PU, h[21:20]}
      |  x[c[1:0]] >=  16'shd3cc; begin begin if (^ (f &  y >> 	4)) begin t[7] =  a &&  byte'(b); t =  f[3]; end else begin casez (e[1:0] + 1) 2: begin t[4:2] ^= f[a +: 1]; t =  ((g ? y[2:2] :  s3) ? t // y + z
  ^  a : // y + z
   f /* x */ ===  c) /* x */ <<  ((c || 	e) <=  s3[1:1]); end default: begin t *= ((k ? 'h0 :  g) |  y) ===  ~^ (b |  /* x */ y); end endcase t[8:1] =  (h *  2 ||  x[0:0])  >>  0; end end t[1] >>= 'h7 &&  b; casex ({a, b}) 2'b1x: begin begin if (h[26:19]) begin t >>= h ^~  (g >>  8 &&  k[22:8] !=  y); end else begin t[6:1] =  t[s3 +: 3]  +  x[2:2]; end end end 2'b01: begin begin if (h >=  (k[26:24] < 
      t) ? s3[1] :  e ? PU :  e) begin t[7:2] =
 & (4'she &  t[6:2] // y + z
  >  b); t =  x *  (s3 ~^  (c ? e :  t)); end else begin t[1] =  e; end end end 5: begin casex (c) 4'b?00x: begin t &= (s3 >  3) <<  6; end 4'b0x??: begin t <<= ((h // y + z
  ? b : /* x */  9'b11011001)>>  a) -  a // y + z
  *  (4'd8 ||  x); end endcase t[1] =  f >=  c; end default ; endcase end t =  (b ? h :  unsigned'(g[14:10])) !=  ! t[0]; f0 = - 5'd3; endfunction
  reg [69:0] r0;
  always @(posedge clk) begin r0[68:60] <=  g[9:4] <  ~ 18 >=  b; q0 <= r0 ; end
  wire [7:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1107_c1 #(30) u1 (clk, ~ (~^ e), f &&  c |  9'b110000011 %  8, z1, v1);
  reg [7:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]] <= d <  $signed(12 ^  s3); q2 <= m2[h[2:0]] >>> 1; end
  reg signed [11:0] r3 = 0;
  always @(posedge clk) begin r3 <=  ^ ('0 >>  2); q3 <= r3 + 1; end
endmodule
