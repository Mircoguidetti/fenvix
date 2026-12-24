module w_1001(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [96:0] q0, output reg [31:0] q1, output reg signed [32:0] q2, output reg signed [7:0] q3);
  always @(posedge clk) q0 <= 8'sh84;
  always @(posedge clk) q1 <= (|h);
  always @(posedge clk) q2 <= (((a & e) | {2{c}}) - ((c ^ g) ~^ (8'sh68 % $signed(f))));
  always @(posedge clk) q3 <= ((~|i) ^ (i ? (i ~^ $unsigned(h)) : (b[6:0] & $unsigned(f))));
endmodule
