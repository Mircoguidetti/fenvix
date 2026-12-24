module p9(input clk, input [7:0] d, input [2:0] k, output logic [7:0] q, output logic [7:0] r);
  // the loop writes, a second loop reads
  always_ff @(posedge clk) begin int j; j = k;
    for (int i = 0; i < 4; i++) begin q[i] <= d[j[2:0]]; j++; end
    for (int i = 0; i < 4; i++) begin r[i] <= q[j[1:0]]; j++; end
  end
  always_comb begin q[7:4] = 0; r[7:4] = 0; end
endmodule
