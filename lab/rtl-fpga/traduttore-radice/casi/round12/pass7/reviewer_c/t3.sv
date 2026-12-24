module t3(input clk, input vld, input [7:0] a, output logic [7:0] y);
  logic [2:0] i;
  always_ff @(posedge clk iff $countones(a) > 3) y <= a;
endmodule
