module w_7(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [63:0] q0, output reg [96:0] q1, output reg [7:0] q2, output reg [96:0] q3);
  always @(posedge clk) q0 <= ({d[9:2], f[70:3]} >> h);
  always @(posedge clk) q1 <= {d[9:2], f[70:3]};
  always @(posedge clk) q2 <= {c, f[70:3]};
  always @(posedge clk) q3 <= ((($unsigned(b) ? d : f) & (3'sh2 ~^ e)) % d);
endmodule
