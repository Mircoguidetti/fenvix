module w_1005(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [32:0] q0, output reg signed [32:0] q1, output reg [0:0] q2, output reg [0:0] q3);
  always @(posedge clk) q0 <= 90'(40'((b[4:4] & a)));
  always @(posedge clk) q1 <= 8'(((g / h) | (e / b)));
  always @(posedge clk) q2 <= (((h % c) * (~^c)) >> 6);
  always @(posedge clk) q3 <= 8'sh69;
endmodule
