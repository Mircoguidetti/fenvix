module gf2009(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [0:0] q1, output reg [31:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [69:0] r0;
  always @(posedge clk) begin r0 <=  ~|
({PU, PU} >>>  3); q0 <= r0 ; end
  reg [69:0] r1;
  always @(posedge clk) begin r1[69:58] <=  a >>>  5; q1 <= r1 + 1; end
  int unsigned r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PU; else r2[d[1:0] +: 2] <=	 a <=  $signed({1'(e), f, h[22:22]});
  always @(posedge clk) q2 <= r2;
  always @(negedge clk) q3 <= r2 <<< c[c[1:0]]
      ? 4'(c[c[1:0]]) :  r2 &&  f;
endmodule
