module w_29(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [64:0] q0, output reg signed [96:0] q1, output reg signed [0:0] q2, output reg [0:0] q3);
  always @(posedge clk) q0 <= ((~^((b / 3'h2))) && ((i >>> {a,i}) / (f >> {a,i})));
  always @(posedge clk) q1 <= (((c < b[5:5]) | (i + a)) ~^ (h[29:8] != (~^(7))));
  always @(posedge clk) q2 <= ((b & (c != a)) >>> 6);
  always @(posedge clk) q3 <= {2{a}};
endmodule
