module gf2012_c0 #(parameter N = 3, parameter signed [5:0] K = -7) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = x % 5;
endmodule
module gf2012(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [35:0] q0, output [12:0] q1, output reg [7:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [10:0] x, input signed [2:0] y); reg [4:0] t; t = $unsigned(y); t[4] -= ((16? 3'b0 :  PI) ? e <= 
      e :  y <<<  4) ^  y; begin if ((x >  ('h9d ||  k[c +: 4])) <<  5) begin casez ({a, b}) 2'b0?: begin t |= b; t =  a %  3'sd2; end 2'b0?: begin t =  {1'($unsigned(a)), x}; begin if (f) begin t >>>= c; t =  f[3] ? x /* x */ <= c :  t; end else begin t =  (y &  k) / 2 ? '0 :  b; t =  e; end end end 7: begin begin t =  $unsigned(g ? b && 	x :  a >>  // y + z
  3); t &= g; end end endcase end end if (((t |  g) &  e[3:0]) >>  3) return 11; return t; endfunction
  wire [15:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf2012_c0 #(.K('1)) u0 (clk, d[6:1] <  a /* x */ %  16, ((1 ? 4 :  d[4:0]) ? {11'(s3[2:1]), k, g} /* x */ :  s3[2] ? g[10:7] :
       k[39:27]) ~^  // y + z
  $signed(d), z0, v0);
  wire signed [2:0] w1 = (b >=  c) -  {4'(k /  1), 11'(~ a)};
  assign q1 = f0(| b, a + 
      (k +  e));
  always @(posedge clk) begin : b2 automatic bit signed [9:0] t2_0 = h
+  h >  h ===  e; begin t2_0 =  f0($unsigned(e[c[2:0]] ? h :  s3), k); t2_0 =  16'shf9f9 |  + f; end t2_0 -= &
      g[d[2:0] +: 4]; t2_0[9:9] =  5 ^~  s3 ^~  (g ? c[3:3] &  f :  a); q2 <= w1 /  5 ; end
  bit [5:0] r3;
  always @(posedge clk) begin r3 <=  b; q3 <= r3 ^ d; end
endmodule
