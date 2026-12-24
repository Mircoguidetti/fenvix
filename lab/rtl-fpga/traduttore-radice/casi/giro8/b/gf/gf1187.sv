module gf1187(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output signed [31:0] q1, output reg [7:0] q2, output [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= {d, d, PU};
  wire signed [35:0] w1 = ~& (^ e[s3]) ^  ($unsigned(c)	||  ~| /* x */ e);
  assign q1 = (('h28fafb62 ? s3 :  b) >>  /* x */ 2) *  s3[2:2];
  logic signed [7:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1; else r2 <=  + (^ b==  (d ? b :  a));
  always @(posedge clk) q2 <= r2;
  wire [2:0] w3 = k >>>  f ~^  e;
  assign q3 = 18;
endmodule
