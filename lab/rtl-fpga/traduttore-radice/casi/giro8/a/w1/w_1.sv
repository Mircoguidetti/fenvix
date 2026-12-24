module w_1(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [63:0] q0, output reg [64:0] q1, output reg [96:0] q2, output reg [32:0] q3);
  always @(posedge clk) q0 <= {d[9:2], g};
  always @(posedge clk) q1 <= (((a <<< i) == (b ? g : 70'sh1123b18138926c59d)) - {b, b});
  always @(posedge clk) q2 <= (((c == $signed(e)) | ($signed(g) / h)) & ({3{c}} && (g + e)));
  always @(posedge clk) q3 <= (a >>> b);
endmodule
