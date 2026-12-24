module min1(input clk, input [2:0] n, output reg [7:0] c);
  integer i;
  always @(posedge clk) for (i = 0; i < n; i = i + 1) c <= c + 1;
endmodule
