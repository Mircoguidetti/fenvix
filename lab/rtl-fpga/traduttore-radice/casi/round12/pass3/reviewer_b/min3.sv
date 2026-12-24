module min3(input clk, input [3:0] n, input [7:0] d, output reg [7:0] a, output reg [7:0] b);
  // two stages of a pipeline inside a loop
  integer i;
  always @(posedge clk) for (i = 0; i < n; i = i + 1) begin a <= d; b <= a; end
endmodule
