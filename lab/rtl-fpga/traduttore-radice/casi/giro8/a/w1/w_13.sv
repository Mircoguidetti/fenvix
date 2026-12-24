module w_13(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [63:0] q0, output reg [0:0] q1, output reg [7:0] q2, output reg signed [64:0] q3);
  always @(posedge clk) q0 <= ((-((8'h57 - i))) % ((e + 3'sh1) - (e | c[31:25])));
  always @(posedge clk) q1 <= ((($signed(b) % c) >>> h) >= ((3'sh1 >> f) + 70'sh3423c78324abc750db));
  always @(posedge clk) q2 <= (((h >>> b) <<< a) <<< f);
  always @(posedge clk) q3 <= (|70'sh7d9e57ba4785cb59e);
endmodule
