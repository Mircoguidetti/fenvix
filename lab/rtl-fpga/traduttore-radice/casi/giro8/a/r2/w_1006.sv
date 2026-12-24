module w_1006(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [64:0] q0, output reg signed [31:0] q1, output reg [0:0] q2, output reg [64:0] q3);
  always @(posedge clk) q0 <= (((!$unsigned(g)) - (f - $signed(e))) % ((a << h) - (f >>> 6)));
  always @(posedge clk) q1 <= {4{b}};
  always @(posedge clk) q2 <= (((8'h23 >>> f) + (-d[42:23])) ^ 40'((i ~^ $signed(g))));
  always @(posedge clk) q3 <= ((d - (i - h)) - i);
endmodule
