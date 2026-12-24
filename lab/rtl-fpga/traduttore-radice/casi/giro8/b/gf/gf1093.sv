module gf1093(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [12:0] q1, output reg [32:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [3:0] r0;
  always @(posedge clk) begin r0 <=  a; q0 <= r0 ; end
  reg signed [32:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PS; else r1 <=  g <= 
      h ? d[7:3] %  16
      :
 '0 << 
9;
  always @(posedge clk) q1 <= r1;
  t5 r2;
  always @(posedge clk) begin r2 <=  a +  r1 ==  ! (e ? d[d[2:0] +: 4] // y + z
  :  k); q2 <= r2 ^ d; end
  reg signed [47:0] r3;
  always @(posedge clk) begin r3 <=  ! 3 -  ({PU, f} ? e -  9'd241 :  c * 
      c[3:1]); q3 <= r3 ; end
endmodule
