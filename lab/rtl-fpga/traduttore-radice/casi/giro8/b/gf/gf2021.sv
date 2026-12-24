module gf2021_c3 #(parameter N = 1, parameter signed [5:0] K = 18) (input clk, input signed [32:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = y - x;
endmodule
module gf2021(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [63:0] q1, output reg signed [32:0] q2, output [11:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic t5 t0_0 = PU <=  c[c[1:0]]; t0_0 =  (s3 ? e :  t0_0) ==  b; t0_0[3:3] =  f[a +: 2] <<  4 ==  $unsigned(b -  8); casez (s3) 3'b010: begin begin if ($unsigned(g[6] -  a)) begin t0_0[2] *= b |  k[35:31] ? s3 :  c[3:3]; end else begin begin if (((b ? g :  b) ? 9'b110111110 : // y + z
   9'sh183) +  a) begin t0_0 =  {t0_0}; t0_0 =  {a, h} ==  - g[15:14]; end end end end end 4'd10, 3: begin t0_0 =  ((c ? d	:  a) ? 3 :  a) *  16'd33651; end 3'b?0?: begin begin if (~| 8'sh25) begin t0_0 ^= (e ^~  b) +  g[c]; t0_0[2:2] =  $unsigned(h[c +: 2]) ||  g[13:13]; end end end 3'd0: begin casex ({a, b}) default ; 2'b0x: begin begin t0_0 += e!=  (a !=  /* x */ 33'b10110001001010110010101100111001 |  t0_0); end end endcase t0_0 =  c; end default: begin t0_0 =  c[c[1:0]]; t0_0 >>>= (e <= 
      1'd1) >>>  6 !=  e; end endcase q0 <= + c[3:3] ; end
  reg signed [47:0] w1; always @* begin w1 = h; w1[20:19] =  (e[c[2:0]] ~^  f)
/  3 >  (e  -  15 &  'hc); end
  always @(posedge clk) q1 <= w1;
  logic [69:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 88; else r2[69:65] <=  $signed(b);
  always @(posedge clk) q2 <= r2;
  wire [3:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf2021_c3 #(.N(10), .K(-9)) u3 (.clk(clk), .x(k >>>  1'd0), .y(e !=   (a ^  r2[43] <<  4)), .v(v3), .z(z3));
endmodule
