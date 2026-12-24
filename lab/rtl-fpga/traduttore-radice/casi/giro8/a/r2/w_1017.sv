module w_1017(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [7:0] q0, output reg signed [31:0] q1, output reg [31:0] q2, output reg [7:0] q3);
  always @(posedge clk) q0 <= ((a & (c | e)) << i);
  always @(posedge clk) q1 <= (a & ({4{a}} > (g * b)));
  always @(posedge clk) q2 <= b;
  always @(posedge clk) q3 <= (({a, g} >= (!g)) * h);
endmodule
