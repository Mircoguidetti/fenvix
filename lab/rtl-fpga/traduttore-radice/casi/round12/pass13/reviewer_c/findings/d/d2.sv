module d2(input clk, input [3:0] a, output logic [3:0] y);
  logic [1:0] e [2]; initial begin e[0] = 2'd3; e[0] <= 2'd0; e[1] <= 1; end
  always_latch if (e[0][1]) y = a;
  always_ff @(posedge clk) e[0] <= a[1:0];
endmodule
