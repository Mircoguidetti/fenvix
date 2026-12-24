//C clk=2
module q_dep1b(input clk, input we, input [3:0] a, input [7:0] d, output [7:0] q); reg [7:0] m [2:2]; always @(posedge clk) if (we) m[a] <= d; assign q = m[a]; endmodule
