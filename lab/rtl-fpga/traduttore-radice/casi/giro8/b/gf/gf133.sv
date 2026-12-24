module gf133_c2 #(parameter N = 7, parameter signed [5:0] K = -6) (input clk, input [3:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x - K; assign v = ~y;
endmodule
module gf133(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [32:0] q1, output [11:0] q2, output reg signed [31:0] q3, output signed [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [7:0] x, input signed [7:0] y); reg [8:0] t; t = d[d[2:0] +: 1]; case (c[1:0]) 3'd1, 0: begin case (s3) 3'd6: begin begin if (c[3:3] /  3 ? t :  (x ? c :  PU) %  5) begin t <<= {d, s3}; t =  $unsigned(t[s3 +: 3] <<  7); end else begin t =  f &&  y; end end end 7: begin begin if (a &&  s3 <<  1) begin t =  - (c ? a :  19)
^~  k[29:12]; t[d[1:0] +: 2] =  &  {k} +  'h7d; end else begin t =  signed'(a)  >>  0; end end t =  {1{x}}; end default: begin t =  d |  c; end endcase t =  {d, 3'(h
      >  // y + z
  s3), 8'(5'b100)}	<<<  1; end default: begin t =  a; t[5:1] =  y; end endcase if (k) return ~& a; return t; endfunction
  function automatic signed [3:0] f1(input [3:0] x, input signed [2:0] y); reg signed [4:0] t; t = s3 <=  c; t =  f %  4 != 
f ~^  f; t *= g[15:13] <  c; if ((15 ? b :	 33'd4614462078) <  ~| b %  5'd9) return s3 -  h %  3'sd2  >  8'd229; return t; endfunction
  logic [11:0] r0;
  always @(posedge clk) begin r0 <=  ('0 ? ^ e :  $signed(b)) -  (16'd23416 -  b ? 32'd1382159295 :	 | g[7]); q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic [6:0] t1_0 = (c ^~  ~| d) &  (b // y + z
  *  h |  (k	|  d[5:4])); begin if (5) begin begin if (5'sh10) begin t1_0 =  s3[2:1] ? h	===  $unsigned(b) :  b &&  | t1_0; end else begin t1_0 <<<= | (d &&  k) ^~  /* x */ 4'sh2; end end end end case (c[1:0]) -2: begin t1_0 *= f1(4'(s3) ||  e, ~| (g[14:12] -  s3)); t1_0[6:6] <<<= g; end 5: begin t1_0[3:0] <<= $signed(- h); end 1: begin t1_0[5] <<= e[4:0] /  5'd9; case (d[7:5]) 3'd7: begin t1_0 += f1(c||  c, int'(b)); end 3'd0: begin begin t1_0 =  c == 
      s3 <= 	g ~^  'h0; end end 3'd2: begin t1_0[6:4] =  (b >>>  4 &   ^ d) <  g; end default: begin begin if ((a||  // y + z
  t5'(h)) ^~  ~^ r0[11:10]) begin t1_0 =  g[11]; end end end endcase end 1: begin t1_0[1:0] =  a; end endcase t1_0[4:3] =  ~| // y + z
  (! {h}); q1 <= a ~^  (a >>  3) +  (k ? a :  a) ; end
  wire [3:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf133_c2 #(18) u2 (clk, ~^ b, b ^  g, z2, v2);
  logic [47:0] r3 = 1;
  always @(posedge clk) begin r3 <=  {h, e}; q3 <= r3 + 1; end
  wire [7:0] w4 = 'h4b ==  {c, a} &&   k >>  3;
  assign q4 = (r3 <<  9)  - 
      a;
endmodule
