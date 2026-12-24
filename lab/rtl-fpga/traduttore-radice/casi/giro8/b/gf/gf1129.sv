module gf1129_c0 #(parameter N = 2, parameter signed [5:0] K = 4) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y >>> 1;
endmodule
module gf1129(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [35:0] q0, output reg [7:0] q1, output reg [0:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [10:0] x, input signed [7:0] y); reg [8:0] t; t = x; t[8:5] |= {d[d[7:5]]}; begin if ((k >>>  9 |  a	>>  f)	<<<  (h <=  f[7:4] ===  b)) begin t[8] =  14; begin if ({4{4'(h[c +: 3])}} /  16 ===  | k) begin t =	 20'(g[d[3:0]] ==  1'sh1); end else begin t[5] =  ~| (k[36:0] || 
d ? k >>>  4 :  k); case (d[7:5]) 4: begin t[5:2] &= d !=  2 &  PS; t[8] += h[23:5] %  5'd9	^  k; end 4'd4, 0: begin t[7:7] &= h ||  h // y + z
  /  8 ? f[1] ===  y[5:1] %  8 :  g; t *= a	-  c[2:2]	>>  4; end 2: begin t =  k ? y <<  8 :  b; end default: begin t[4:3] =  f /* x */ <<<  2; end endcase end end end end if ({a, h}) return (g  ^~  y) -  b; return t; endfunction
  function automatic [9:0] f1(input [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = {6'(16)}; t =  ((k ? t :  h[0]) <=  (f |  d)) / 
5; f1 = + (16'sh95a1 !=  h[d[4:0]] ? k :	 $unsigned(f[11:10])); endfunction
  wire [15:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf1129_c0 #(.K(3'd7)) u0 (clk, $unsigned(~| d) /* x */ >>>  9, d, z0, v0);
  reg [15:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else case (e[1:0] + 1) 2: begin r1 <=  ((a &&  g) |  k[12] *  g) <  16'shad6c; end 2: begin case (c[1:0]) -3: begin r1[8] <=  (3'd4 &  // y + z
  g) <  k[20:4]; end endcase r1[7] <=  (f /  1 | d[6:6] >=  c) + 	(h  >=  e[7:7] /* x */ |  f); end endcase
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic signed [2:0] t2_0 = ~& (d[7:6] >  (h[20] ^  r1[15:13])); automatic logic [2:0] t2_1 = b; t2_1 =  ~ (k >>  8); t2_1 =  a -  e[d[7:5]] ^~  (9'd311 < 
f |  /* x */ c); q2 <= ~| d[c[2:0]] ; end
  logic [47:0] r3 = 0;
  always @(posedge clk) begin r3 <=	 f0(a, $unsigned(b)) &&  (b ? 2'sh2 >=  r1 :  a // y + z
  >  s3[0]); q3 <= r3 ^ d; end
endmodule
