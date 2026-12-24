module gf1197(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output signed [31:0] q1, output signed [31:0] q2, output reg signed [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [32:0] r0 = 0;
  always @(posedge clk) begin r0 <=  a; q0 <= r0 + 1; end
  wire [35:0] w1 = $unsigned(b) <=  2'sh1;
  assign q1 = (h ? d >  b	:  c) |  // y + z
  s3 /  // y + z
  2;
  wire [19:0] w2 = f ^~  c;
  assign q2 = ! {r0, h[c +: 3]};
  reg [3:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[c[2:0]][1:0] <= w2[16:12]; if (b) m3[c[2:0]][3:2] <= 4'(e[3:0]); end q3 <= m3[c[2:0]] >>> 1; end
endmodule
