module u03(input logic clk, input logic [8:0] a, output logic [7:0] y);
  always_ff @(posedge clk) begin int k; k = 0; for (int i = 0; i < 3; i++) begin y[k] <= a[i]; k = k + 4; end end
endmodule
