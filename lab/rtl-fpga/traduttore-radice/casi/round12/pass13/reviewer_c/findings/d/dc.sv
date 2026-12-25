module dc(input clk, input [3:0] a, output logic [3:0] y, z);
  logic p = 0; logic x;
  always_ff @(posedge clk) begin p = a[0]; if (a[1]) p = 0; end
  always_ff @(posedge p) y <= y + 1;
  logic q=0; always_ff @(posedge clk) begin q = 1; q <= 0; end
endmodule
