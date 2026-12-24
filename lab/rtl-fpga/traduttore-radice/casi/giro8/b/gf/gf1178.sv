module gf1178(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [7:0] q1, output reg signed [3:0] q2, output [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [7:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[c[2:0]][3:0] <= d < 
      d; if (b) m0[c[2:0]][7:4] <= b; end q0 <= m0[h[2:0]] ; end
  always @(negedge clk) q1 <= {PU};
  logic [69:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else r2[45] <=  k;
  always @(posedge clk) q2 <= r2;
  wire [35:0] w3 = 0 ==  ('h5e === 	e) >>  f[d[2:0] +: 1];
  assign q3 = (k ~^  1'sh1 <<<  e) -  (c %  7 & 
f);
endmodule
