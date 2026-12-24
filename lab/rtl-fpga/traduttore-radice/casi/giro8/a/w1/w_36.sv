module w_36(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [63:0] q0, output reg signed [0:0] q1, output reg signed [96:0] q2, output reg [96:0] q3);
  always @(posedge clk) q0 <= (((i ~^ 40'h8157f36b5f) + (-$unsigned(h))) > ((a ? e[64:50] : f) && (a & i)));
  always @(posedge clk) q1 <= b[2:0];
  always @(posedge clk) q2 <= ((($signed(f) ~^ $signed(c)) % (7 % $unsigned(b))) ^ ((b ? h : a) * (i <<< 40)));
  always @(posedge clk) q3 <= (^e);
endmodule
