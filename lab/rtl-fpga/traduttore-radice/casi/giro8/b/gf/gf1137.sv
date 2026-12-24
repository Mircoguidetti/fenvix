module gf1137_c2 #(parameter N = 6, parameter signed [5:0] K = 11) (input clk, input signed [8:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = K + y;
endmodule
module gf1137(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output signed [12:0] q1, output [6:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input signed [2:0] y); reg signed [4:0] t; t = t; begin if (f	<  14 +  g) begin t[4:4] =  $signed(b % 
      2 +  (a >=  t)); t |= b; end end begin if ((b &&  g +  x) /* x */ ==  e[7:6]) begin begin if (e ? 32'd3749046021 :  e[5:2]) begin t =  d ? t :  s3[2:2]; t[4:4] =  ~&
      (^ y); end else begin t =  (9'(t) ==  h[22]) %  7; t[2:1] = // y + z
   g
^  g; end end end else begin t =  h[25:7]; begin if ((c ===  (9'd45 ===  c)) >=  s3) begin casex (s3) 4'd0, 0: begin t =  (t ? PS :  1'sh0) ||  h; end endcase end else begin t =  {2'(b |  s3 ? f /* x */ :  c[3:3]), 2'(c[2])}; case ({a, b}) 5: begin t =  - b <=  d[6:3]; end endcase end end end end if (h >  e ? {h, x[3], c} &  16 >  e :	 s3 +  h ^  h) return s3[2:1] >=  f; return t; endfunction
  reg [7:0] r0;
  always @(posedge clk) begin r0 <=	 a ===  a; q0 <= r0 ; end
  wire [19:0] w1 = (c *  h[31:31] <=  3'd4) // y + z
  <<  2;
  assign q1 = (g  ? s3	:  f) <=  d;
  wire [3:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf1137_c2 #(.N(5), .K(-8)) u2 (clk, $unsigned(f |  {e, a}), {e, a, 8'({h[29]})}, z2, v2);
  reg signed [11:0] r3 = 1;
  always @(posedge clk) begin r3 <= // y + z
   ^ e; q3 <= r3 ^ d; end
endmodule
