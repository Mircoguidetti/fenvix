module gf125_c1 #(parameter N = 7, parameter signed [5:0] K = 12) (input clk, input [3:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf125(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output [15:0] q1, output reg [32:0] q2, output reg [31:0] q3, output reg [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic signed [47:0] t0_0 = + (c ? b :  d[5]); automatic logic signed [3:0] t0_1 = !
(d[7:7] *  s3 + 
      8'sh20); automatic logic signed [30:0] t0_2 = e >>  c[1:0]; case (d[7:5]) 1: begin t0_0 =  {e}  ? a :  a; t0_2 += 20'(b) ===  (h ^  c >>>  t0_2); end -2: begin begin if (~^$signed(f[1]) <=  b) begin t0_2 =  - /* x */ t0_1; begin if (16) begin t0_2[c[1:0] +: 3] =  g[14:11] <  t0_2 >=  8'b10110010 *  t0_2 &&  t0_0; t0_0[7:5] <<= t0_0; end end end else begin case (c[1:0]) 2'd0: begin t0_2 |= ! c ? & /* x */ d :  g -  h[g[4:0]]; t0_2 =  unsigned'(g	? t0_0[20:16] :  f[s3 +: 4]); end 2'd0: begin t0_2 =  (3'd2 ? a :  t0_0 | b) ^  (a !=  c /* x */ |  PI); end -2: begin t0_1 =  (b & 
10) >=  /* x */ (t0_2[6:5] >=  s3[2:2] ^~  f); end 3'd6, 3: begin t0_1 =  unsigned'(~^ k); end endcase begin if (g <  s3) begin t0_2 =   1'b0 |  c ==  t0_2[a +: 1]; end else begin t0_0 =  (& 1 ? b :  t0_2[26:10]) !=  (c ? g[d[3:0]] :  ^ e); t0_1 =  (h ? f -  s3 :  ~&a) <<<  5; end end end end end 3'd5: begin t0_1 =  f; case (c) 5'd19, 0: begin t0_1 =  g ~^  (f ? k :  d); end 5'd26, 1: begin t0_0[13:13] =  ~ g; end 4'd5: begin t0_1 =  b; end 5'd10, 1: begin begin t0_0[35:35] *= f[10:8] ~^  - (~ f); t0_1 ^= 4'd10 <<  0; end end default ; endcase end 1: begin begin if (f ===  d) begin t0_2 >>>= k[12]; end else begin t0_1[3:3] >>>= {s3}; end end end default: begin t0_1 =  'hbd <<<  7 ~^  {11'(b), g}; end endcase t0_2[29:28] =  d[4:3] && 
4'sh1; begin if (t0_2[25:23] >  (c
-  f) %  5'd9) begin casex (d[7:5]) 3'bxxx: begin begin t0_0 =  ! e ^~  (t0_1 ^~  d[d[2:0] +: 1]
      ^~  g); end end endcase end end q0 <= t0_2 !=  (e[0] >=  k) +  t0_2 ; end
  wire [7:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf125_c1 #(.K(18)) u1 (.clk(clk), .x(~|	(c ? k[28:25] :  f)), .y(unsigned'(b ? '1 :  a > 
      b)), .v(v1), .z(z1));
  reg signed [11:0] r2;
  always @(posedge clk) begin begin if (d) begin begin if (g[10:0] <<  1) begin r2[d[1:0] +: 1] <=  e[6]; end end end end q2 <= r2 + 1; end
  shortint r3;
  always @(posedge clk) begin r3[4] <=   h[1:0]<<  8; q3 <= r3 ; end
  reg [11:0] w4; always @* begin w4 = {9'(c ==  (r3[8] |  b)), 9'(a == 
(r2[3:0] ^  d))}; w4 =  'h6cf724f5; end
  always @(posedge clk) q4 <= w4;
endmodule
