module gf1037_c2 #(parameter N = 5, parameter signed [5:0] K = -4) (input clk, input signed [8:0] x, input [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y - x;
endmodule
module gf1037_c3 #(parameter N = 6, parameter signed [5:0] K = 1) (input clk, input [32:0] x, input [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf1037(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [12:0] q1, output [35:0] q2, output [35:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input signed [7:0] y); reg signed [8:0] t; t = b >>>  6; t >>= $signed(9'(s3)) ^  (g[a +: 1] ? f /  4 :  t); t =  k ~^  5'd10; f0 = {t[6:3], PU, e}; endfunction
  function automatic signed [9:0] f1(input signed [10:0] x, input [7:0] y); reg signed [4:0] t; t = c; begin if (t[4] *  t >=  (3'd2
? 3 :  7) ^  (b ==  e ^~ x)) begin t &= ^ /* x */ (~ c ==  h); t[2:1] <<<= h !=  $signed(x +  b); end else begin begin if (s3 ===  (y[c +: 2] ? x :  5'd6) ||  (h !=  s3 ? $signed(e[5:5]) :  t /  8)) begin begin if (t5'(a)) begin t[4:1] =  5'b1000 ~^  {3'(a), PS, e[3]}; t[0] =  d ? (k |  g) <  12 :  b; end end case (e[1:0] + 1) 3: begin t =  (y ^~  t) %  3; end default ; endcase end end end end if ($signed(33'shc4f3b269 *  x[6:5]) ? x !=  c[0:0] :  {x}
+  'h6e1ebf7c) return {d[a +: 1], y, PU}; return t; endfunction
  logic signed [15:0] r0 = 0;
  always @(posedge clk) begin casex (d[7:5]) 3'b10?: begin begin if ($unsigned(f)) begin begin if (a /  1) begin r0 <=  (g[10:0]  ==  s3 +  b) +  ~|b; end end r0 <=	 b; end end begin r0 <=  (s3 |  d) *  b ==  ($signed(11) &&  h[27:20]); begin if (9'd325  ^  $signed(8) ? a |  e &&  // y + z
  f :  e) begin r0[12:11] <=  (g[15:11] ? d[1] :  e) ? - e :  g[15:7]; end end end end 3'b?1x: begin begin begin if (~ (^ h /  1)) begin r0 <=  (s3 ^~  h) >>  9; r0 <=  - $unsigned(d[6:4] ? b :  e[6:6]); end end begin if ({k, d[s3]}) begin r0[13:10] <=  h <  ~&
      s3; r0[13:10] <=  - PI; end end r0 <=  & (h[23:14] >=  (8'd200 |  a)); end r0 <=  c <<<  & f; end endcase q0 <= r0 + 1; end
  reg signed [3:0] m1 [0:7]; always @(posedge clk) begin m1[s3][1:0] <= ~ (h ^  f[12:10]) +  g[15]; q1 <= m1[s3] ; end
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1037_c2 #(2) u2 (.clk(clk), .x(s3	<=  d), .y(c[2] ? b :  {k, PS, PU}), .v(v2), .z(z2));
  wire [15:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf1037_c3 #(.K(9'sh1e7)) u3 (clk, $unsigned(('1 ===  c) *  c[2:2]), (k[33:32] -  (b &&  d[5:4]))	%  2, z3, v3);
endmodule
