module invr(input clk, input rst, input [3:0] d, output reg [3:0] n);
  wire clk_n = ~clk;
  always @(posedge clk_n) if (rst) n <= 0; else n <= n + d;
endmodule
