module gf104_c0 #(parameter N = 7, parameter signed [5:0] K = -18) (input clk, input [7:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf104_c1 #(parameter N = 5, parameter signed [5:0] K = 14) (input clk, input signed [3:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = K + y;
endmodule
module gf104_c4 #(parameter N = 5, parameter signed [5:0] K = 5) (input clk, input [7:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf104(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [10:0] q0, output [35:0] q1, output reg signed [31:0] q2, output reg [7:0] q3, output [18:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input signed [2:0] y); reg signed [15:0] t; t = {4{s3[1]}}; begin t &= - (~ t); case ({a, b}) 2'd0: begin t =  y[1:0] ===  (a ? {2{PU}} :	 {a}); end 2'd0: begin t =  (b
^  k) >=  (t & 
      e) ===  (y[2:1]
      ^  {PS}); begin if (s3) begin t[13:12] >>= $signed({2{PS}}); end else begin t =  $unsigned(b ^~  // y + z
  y // y + z
  <<  3); end end end default: begin t[15:15] =  y >>>  6 ==  b; end endcase t[2] <<= ($unsigned(d) ^~  a) -  - k; end if (3'sh2 ? e
!=  e[4:3] >  g[10] :  f -  a) return f &  (e[7:7] |  2'sh3 >  h); return t; endfunction
  wire [7:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf104_c0 u0 (clk, d, 9'd175 >>  b ? {c} /* x */ :   f ? {4{f}}:  e[1] ? h :
       b, z0, v0);
  wire [15:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf104_c1 #(.N(8), .K(-4)) u1 (clk, ~| t5'(c), a <=  (3'sh3 <  | 32'sh1b2a7ae), z1, v1);
  reg [7:0] r2;
  always @(posedge clk) begin r2[6:6] <=  k /  4'sd5	/  2 ===  h[g[4:0]]; q2 <= r2 + 1; end
  reg [31:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else r3 <=  c;
  always @(posedge clk) q3 <= r3;
  wire [15:0] z4; wire [2:0] v4; assign q4 = {z4, v4};
  gf104_c4 #(.K('1)) u4 (.clk(clk), .x(f !=  (r3 ~^  b) ? r3
:  (s3 ==  k) /  4), .y(8'shbe), .v(v4), .z(z4));
endmodule
