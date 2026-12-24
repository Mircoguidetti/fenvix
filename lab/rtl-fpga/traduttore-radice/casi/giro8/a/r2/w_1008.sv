module w_1008(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [96:0] q0, output reg signed [32:0] q1, output reg [7:0] q2, output reg [0:0] q3);
  always @(posedge clk) q0 <= (((g - f) != (d[56:56] + g)) >= ((i >= $signed(c)) * (h * b)));
  always @(posedge clk) q1 <= ((-(40'(e[64:28]))) + ((d + f) % (h / c)));
  always @(posedge clk) q2 <= (-(((i - e) - (h | f))));
  always @(posedge clk) q3 <= ({4{c}} - ((~&($signed(f))) ~^ 40'(d)));
endmodule
