module w_1011(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [0:0] q0, output reg signed [31:0] q1, output reg [96:0] q2, output reg [64:0] q3);
  always @(posedge clk) q0 <= {d[9:2], g};
  always @(posedge clk) q1 <= ((($signed(f) >>> f) <<< {a,i}) + 8'((40'hcd77878d6 * b)));
  always @(posedge clk) q2 <= (((e + $signed(i)) ? (|(b)) : (h[17:14] <<< 6)) - ((a << 40) - (~^(h[22:17]))));
  always @(posedge clk) q3 <= f;
endmodule
