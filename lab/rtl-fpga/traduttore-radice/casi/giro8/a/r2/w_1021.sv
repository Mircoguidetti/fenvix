module w_1021(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [0:0] q0, output reg [63:0] q1, output reg [0:0] q2, output reg [139:0] q3);
  always @(posedge clk) q0 <= (((~|i) <<< 6) % {3{a}});
  always @(posedge clk) q1 <= ((40'(h) ~^ (c * 32'd5)) / ((i[2:1] > a) == (3'h5 - 3'h6)));
  always @(posedge clk) q2 <= (((c + a) >> b) << 6);
  always @(posedge clk) q3 <= (~^c);
endmodule
