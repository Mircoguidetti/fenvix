module w_26(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [7:0] q0, output reg signed [63:0] q1, output reg signed [139:0] q2, output reg signed [64:0] q3);
  always @(posedge clk) q0 <= (c != (($signed(i) - h) < d[59:55]));
  always @(posedge clk) q1 <= (((|a) * f[72:42]) == (90'($unsigned(f)) ~^ (8'shb3 / a)));
  always @(posedge clk) q2 <= (((i | i) | c) % ((~&c) & (c + i[2:2])));
  always @(posedge clk) q3 <= d;
endmodule
