module w_1039(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [63:0] q0, output reg [0:0] q1, output reg signed [64:0] q2, output reg signed [32:0] q3);
  always @(posedge clk) q0 <= (((c >> f) - ($unsigned(h) == d)) * (!(a)));
  always @(posedge clk) q1 <= (((h + h) & (c ~^ d[60:55])) & ((h % $signed(h)) + g));
  always @(posedge clk) q2 <= (((c == $signed(b)) ^ (~^g)) << a);
  always @(posedge clk) q3 <= ((|e[64:60]) ? ((i | c) - (a ? e : c)) : ((-3 >> 6) % ($signed(c) % d)));
endmodule
