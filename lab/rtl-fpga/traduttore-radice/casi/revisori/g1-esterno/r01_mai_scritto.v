module q(input clk, input [3:0] a, output reg [3:0] o, output [3:0] p);
  reg [3:0] k; reg [3:0] m [0:3]; wire [3:0] w;
  always @(posedge clk) o <= k ^ a; assign p = k | w;
endmodule
