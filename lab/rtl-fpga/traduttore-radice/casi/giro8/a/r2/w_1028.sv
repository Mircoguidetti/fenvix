module w_1028(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [31:0] q0, output reg signed [64:0] q1, output reg [64:0] q2, output reg [7:0] q3);
  always @(posedge clk) q0 <= 3'h4;
  always @(posedge clk) q1 <= ((90'(g[120:77]) <<< 6) * h[29:22]);
  always @(posedge clk) q2 <= (((i % d[52:52]) ? {e, f[70:3]} : (i | $unsigned(b))) - 1);
  always @(posedge clk) q3 <= ($signed(b) % ({3{a}} & (f >>> a)));
endmodule
