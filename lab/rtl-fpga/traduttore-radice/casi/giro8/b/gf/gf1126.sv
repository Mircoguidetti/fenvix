module gf1126_c0 #(parameter N = 9, parameter signed [5:0] K = -13) (input clk, input [7:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf1126(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [23:0] q0, output reg [32:0] q1, output reg [12:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [7:0] x, input [2:0] y); reg [8:0] t; t = ! d %  4 < (b ===  k >>>  5'd9); begin if (f -  k^~  b /* x */ ? {y, e} :  unsigned'(t)) begin case (d[7:5]) -2: begin begin t <<<= b; end case (s3)  4'd6, 3: begin t[6:5] =  s3 >=  {PS}; end -3: begin t[6:2] =  (~& e[c[2:0]] ==  e) /  2; end 4'd10, 1: begin t =  t > 
      s3 ? $signed(8):  x[4:1]; t =  t[6] <<<  6; end endcase end -2: begin begin if ((x ==  (b ^~  f[5:0])) +  // y + z
  x) begin t =  (2'sh1 ? b :  x) <=  (t[0] &&  b) |  - (x[4] ~^  a); t[6:3] =  a; end else begin t[d[1:0] +: 3] =  PI; t =  d[7:6]; end end begin if (~& h) begin t =  (e ? g[5] :  c) <<<  7; end else begin t -= f >=  (~& x ? $signed(s3[2:2]) :  h); end end end 4'd15, 0: begin t =  (d ? ^ e // y + z
  :  a ===  s3[2:2]) |  h; begin if ({2'(4'(~ 11)), h, PS}) begin t[3] =  ~| (+
      $signed(c)); end end end default ; endcase begin if (6 <  a &  ! g[5]) begin begin t[8:8] =  (b
      ||  {2{h}})	^  g; t >>= ~|	(+ '1); end t[6:2] <<<= {7'(~^ h), g, s3}; end end end end t[3:3] =  g[a +: 1]; f0 = ~ (t *  (k[c +: 4] %  16)); endfunction
  wire [15:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf1126_c0 #(.N(1), .K(-2)) u0 (clk, {b, PU, h[25:6]}, s3, z0, v0);
  reg [31:0] m1 [0:7]; always @(posedge clk) begin if (g[13:4] <<<  0) m1[c[2:0]] <= $signed(~^ (c ? d :  a)); q1 <= m1[h[2:0]] + e; end
  logic [11:0] r2 = 1;
  always @(posedge clk) begin r2 <=  h; q2 <= r2 ; end
  logic [6:0] r3;
  always @(posedge clk) begin case ({a, b}) 2'd0: begin begin if ($unsigned(d ^~  a) !=  f >>  2) begin r3[3:3] <=  $unsigned(k) *  (c ? g &&  b /* x */ : d); end end end -1: begin r3 <= // y + z
   a; r3[5:4] <=  (a <<  8 !=  f0(b, b)) <<  6; end 6: begin begin r3[6:5] <=  f; r3[6:0] <=  {PS, k, f}; end end 2'd1: begin r3[2:0] <=  c[3:3]; begin if (~^ (a /* x */ <<<  (h ? a :  PS))) begin casex (c[1:0]) default: begin r3 <=  9'(h); r3 <=  f0(a, f) &  (r2[10:0] ? e :  ~^f); end 3'd2, 0: begin r3 <=  a; end -2: begin r3 <=  g ==  2'd1; end endcase end end end default: begin r3 <=  c[3:3] // y + z
  ==  1'd1; r3[5:5] <=  byte'(3'sh4  !=  1'sh1 ~^  s3); end endcase q3 <= r3 ^ d; end
endmodule
