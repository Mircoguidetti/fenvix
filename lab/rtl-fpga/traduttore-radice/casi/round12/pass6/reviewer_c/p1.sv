module p1(input clk, input [7:0] d, input [2:0] k, output logic [4:0] q, output logic [4:0] r);
  task automatic sh(input int n); for (int i = 0, j = n; i < 5; i = i + 1) begin q[i] <= i == 0 ? d[0] : q[i-1]; j = j + 1; end endtask
  always_ff @(posedge clk) begin sh(k); end
  always_ff @(posedge clk) begin int i; i = 0; while (i < 5) begin r[i] <= i == 0 ? d[0] : r[i-1]; i = i + 1; if (d[7] && i > 3) break; end end
endmodule
