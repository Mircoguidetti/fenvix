module a1(input clk, input ld, input [2:0] n, input [7:0] d, input [2:0] a, output reg [7:0] y [0:7]);
  integer i;
  always @(posedge clk) if (ld) y[a] <= d; else for (i = 0; i < n; i = i + 1) y[(i + a) % 8] <= y[i] + d;
endmodule
