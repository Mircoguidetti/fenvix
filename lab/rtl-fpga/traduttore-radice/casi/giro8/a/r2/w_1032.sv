module w_1032(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [139:0] q0, output reg [32:0] q1, output reg signed [0:0] q2, output reg signed [0:0] q3);
  always @(posedge clk) q0 <= (((b - 40'h23d3ff86bd) % (h + $signed(c))) ^ ((g <= g) > (40'h7166feb74e + e)));
  always @(posedge clk) q1 <= ((&a) >> f);
  always @(posedge clk) q2 <= ((~((a && d))) ? ({c, b} - (e ~^ a)) : ((e / h[27:13]) || (h & h[16:6])));
  always @(posedge clk) q3 <= (40'((i % c[7:6])) >= (h - ($signed(e) || 7)));
endmodule
