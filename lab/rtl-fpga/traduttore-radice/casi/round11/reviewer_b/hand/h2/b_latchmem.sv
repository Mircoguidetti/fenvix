//C clk=2
module b_latchmem(input clk, input we, input [1:0] a, input [7:0] d, input [1:0] ra, output [7:0] q); reg [7:0] m [0:3]; always_latch if (we & ~clk) m[a] = d; assign q = m[ra]; endmodule
