module s5(input clk, input a, input [2:0] n, input [7:0] d, output reg [7:0] q);
  integer i;
  always @(posedge clk) if ($sampled(a)) for (i = 0; i < n; i = i + 1) q[i] <= d[i];
endmodule
