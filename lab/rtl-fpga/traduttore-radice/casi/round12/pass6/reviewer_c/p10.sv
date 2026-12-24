module p10(input clk, input [7:0] d, input [2:0] k, output logic [7:0] q, output logic [7:0] r);
  // two processes: one writes in a kept loop, the other reads in a kept loop
  logic [7:0] u;
  always_ff @(posedge clk) begin int j; j = k; for (int i = 0; i < 8; i++) begin u[i] <= d[j[2:0]] ^ r[i]; j++; end end
  always_ff @(posedge clk) begin int j; j = k; for (int i = 0; i < 8; i++) begin r[i] <= u[j[2:0]]; j++; end end
  assign q = u;
endmodule
