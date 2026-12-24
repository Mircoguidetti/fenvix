module gf2001_c0 #(parameter N = 7, parameter signed [5:0] K = -2) (input clk, input [7:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf2001(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [11:0] q0, output reg [31:0] q1, output reg signed [7:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [3:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf2001_c0 #(.N(4), .K(-3)) u0 (.clk(clk), .x($signed(a)), .y(c), .v(v0), .z(z0));
  reg signed [11:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1 <=  c[3]	!=  k *  c !=  a <=  a;
  always @(posedge clk) q1 <= r1;
  always @(negedge clk) q2 <= g ? byte'(c) ~^  g :  {10'(b <  h), f};
  logic [3:0] w3; always @(*) begin w3 = e; case (c) -3: begin w3 =  5'd22 &  17 ? $signed(c) :  k[37:26] ~^  3'd5; end 4'd14: begin w3[2:2] <<= 8
      >  (a ? w3 :  h[28:23]) >=  (f ? h[21:17] :  b); w3 =  (a <<<  5 ? b <=  s3 :	 19) -  ~& (g |  f); end 2: begin w3 =  e > 
      a; begin if (a) begin begin if ('h0 <  19 +  h ? k[s3 +: 4] :  b) begin w3 += g[a +: 1] >>>  4 /* x */ &  (w3	^~  f[s3 +: 1] % 
7); end end end end end default: begin casex (c) 4'b01xx: begin begin if ({c} // y + z
  &&  h) begin w3[0] = /* x */  ~| (s3 &&  f); w3 =  {c, 6'(k)}; end end w3 =  e +  d[1:0]; end 4'b01x0: begin w3 =  {g, 6'(d)}; begin w3 *= ~ h[d[4:0]] -  b; end end 4'bx001: begin w3 =  $unsigned(g) /* x */ %  4'sd5; end endcase begin if (k /  3'sd2 &&  /* x */ s3) begin w3 =  4'(r1[a +: 4]); end end end endcase end
  always @(posedge clk) q3 <= w3;
endmodule
